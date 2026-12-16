if not (which starship | is-empty) {
  mkdir ($nu.data-dir | path join "vendor/autoload")
  starship init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")
}
def _catppuccin_flavor [] { "frappe" }
# ── fzf catppuccin theme ─────────────────────
def --env _set_fzf_theme [] {
    let flavor = (_catppuccin_flavor)
    if $flavor == "frappe" {
        $env.FZF_DEFAULT_OPTS = "--color=bg+:#414559,spinner:#f2d5cf,hl:#e78284 --color=fg:#c6d0f5,header:#e78284,info:#ca9ee6,pointer:#f2d5cf --color=marker:#babbf1,fg+:#c6d0f5,prompt:#ca9ee6,hl+:#e78284 --color=border:#8caaee"
    } else {
        $env.FZF_DEFAULT_OPTS = "--color=bg+:#ccd0da,spinner:#dc8a78,hl:#d20f39 --color=fg:#4c4f69,header:#d20f39,info:#8839ef,pointer:#dc8a78 --color=marker:#7287fd,fg+:#4c4f69,prompt:#8839ef,hl+:#d20f39 --color=border:#1e66f5"
    }
}
_set_fzf_theme


def --wrapped zj [...args] { ^zellij --theme catppuccin-mocha-vivid ...$args }
# ── Lazygit with auto theme ──────────────────
def --wrapped lg [...args] {
    let f = (_catppuccin_flavor)
    with-env { LG_CONFIG_FILE: $"($env.HOME)/.config/lazygit/config.yml,($env.HOME)/.config/lazygit/theme-($f).yml" } {
        ^lazygit ...$args
    }
}

# ── Lazydocker with auto theme ───────────────
def --wrapped lzd [...args] {
    let f = (_catppuccin_flavor)
    ^cp $"($env.HOME)/.config/lazydocker/theme-($f).yml" $"($env.HOME)/.config/lazydocker/config.yml"
    ^lazydocker ...$args
}


def --wrapped bt [...args] { ^btop ...$args }
