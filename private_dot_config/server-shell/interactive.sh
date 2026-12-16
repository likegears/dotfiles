# Shared interactive shell helpers for Bash and Zsh.
if command -v lsd >/dev/null; then
  alias ls='lsd'
  alias l='lsd -l'
  alias la='lsd -A'
  alias ll='lsd -lA'
  alias lt='lsd --tree'
else
  alias ll='ls -lA'
fi

alias wget='wget --hsts-file="$XDG_STATE_HOME/wget/hsts"'
export FZF_DEFAULT_OPTS=" \
    --color=bg+:#414559,spinner:#f2d5cf,hl:#e78284 \
    --color=fg:#c6d0f5,header:#e78284,info:#ca9ee6,pointer:#f2d5cf \
    --color=marker:#babbf1,fg+:#c6d0f5,prompt:#ca9ee6,hl+:#e78284 \
    --color=border:#8caaee"

_catppuccin_flavor() { echo frappe; }
zj() { command zellij --theme catppuccin-mocha-vivid "$@"; }

lg() {
  local f=$(_catppuccin_flavor)
  LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml,$HOME/.config/lazygit/theme-${f}.yml" \
    command lazygit "$@"
}

lzd() {
  local f=$(_catppuccin_flavor)
  command cp "$HOME/.config/lazydocker/theme-${f}.yml" "$HOME/.config/lazydocker/config.yml"
  command lazydocker "$@"
}

bt() { command btop "$@"; }
