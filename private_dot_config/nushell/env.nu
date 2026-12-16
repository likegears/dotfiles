# ── XDG Base Directory ────────────────────────
$env.XDG_CONFIG_HOME = ($env.HOME | path join ".config")
$env.XDG_DATA_HOME = ($env.HOME | path join ".local/share")
$env.XDG_CACHE_HOME = ($env.HOME | path join ".cache")
$env.XDG_STATE_HOME = ($env.HOME | path join ".local/state")

# ── Rust ──────────────────────────────────────
$env.CARGO_HOME = ($env.XDG_DATA_HOME | path join "cargo")
$env.RUSTUP_HOME = ($env.XDG_DATA_HOME | path join "rustup")

# ── Bun ───────────────────────────────────────
$env.BUN_INSTALL = ($env.XDG_DATA_HOME | path join "bun")

# ── npm / pnpm ───────────────────────────────
$env.NPM_CONFIG_CACHE = ($env.XDG_CACHE_HOME | path join "npm")
$env.PNPM_HOME = ($env.XDG_DATA_HOME | path join "pnpm")
$env.PNPM_STORE_DIR = ($env.XDG_DATA_HOME | path join "pnpm/store")

# ── Docker ────────────────────────────────────
$env.DOCKER_CONFIG = ($env.XDG_CONFIG_HOME | path join "docker")

# ── GnuPG ─────────────────────────────────────
$env.GNUPGHOME = ($env.XDG_DATA_HOME | path join "gnupg")

# ── History / State ───────────────────────────
$env.LESSHISTFILE = ($env.XDG_STATE_HOME | path join "less/history")

# ── Conda ─────────────────────────────────────
$env.CONDARC = ($env.XDG_CONFIG_HOME | path join "conda/condarc")

# ── Matplotlib ────────────────────────────────
$env.MPLCONFIGDIR = ($env.XDG_CONFIG_HOME | path join "matplotlib")


use std/util "path add"
path add ($env.CARGO_HOME | path join "bin")
path add ($env.BUN_INSTALL | path join "bin")
path add $env.PNPM_HOME
path add ($env.HOME | path join ".local/bin")
$env.EDITOR = if (which nvim | is-empty) { "vi" } else { "nvim" }
$env.VISUAL = $env.EDITOR
