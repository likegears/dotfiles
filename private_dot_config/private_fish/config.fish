fish_add_path "$HOME/.local/bin"
if status is-interactive
    set -gx EDITOR vi
    command -q nvim; and set -gx EDITOR nvim
    set -gx VISUAL $EDITOR
    if not set -q SSH_AUTH_SOCK; and test -S "$HOME/.1password/agent.sock"
        set -gx SSH_AUTH_SOCK "$HOME/.1password/agent.sock"
    end
    command -q direnv; and direnv hook fish | source
    command -q zoxide; and zoxide init fish | source
    command -q starship; and starship init fish | source
    _set_fzf_catppuccin_theme
end
