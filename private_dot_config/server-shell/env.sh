# ── XDG Base Directory ────────────────────────
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"

# ── Rust ──────────────────────────────────────
export CARGO_HOME="$XDG_DATA_HOME/cargo"
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"
[ ! -r "$CARGO_HOME/env" ] || . "$CARGO_HOME/env"

# ── Bun ───────────────────────────────────────
export BUN_INSTALL="$XDG_DATA_HOME/bun"


# ── npm / pnpm ───────────────────────────────
export NPM_CONFIG_CACHE="$XDG_CACHE_HOME/npm"
export PNPM_HOME="$XDG_DATA_HOME/pnpm"
export PNPM_STORE_DIR="$XDG_DATA_HOME/pnpm/store"

# ── Docker ────────────────────────────────────
[ ! -d "$XDG_CONFIG_HOME/docker" ] || export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"

# ── GnuPG ─────────────────────────────────────
[ ! -d "$XDG_DATA_HOME/gnupg" ] || export GNUPGHOME="$XDG_DATA_HOME/gnupg"

# ── History / State ───────────────────────────

export LESSHISTFILE="$XDG_STATE_HOME/less/history"
export VIMINFOFILE="$XDG_STATE_HOME/vim/viminfo"

# ── Maven ─────────────────────────────────────
[ ! -r "$XDG_CONFIG_HOME/maven/settings.xml" ] || export MAVEN_OPTS="-Dmaven.user.settings=$XDG_CONFIG_HOME/maven/settings.xml ${MAVEN_OPTS:-}"

# ── Matplotlib ────────────────────────────────
export MPLCONFIGDIR="$XDG_CONFIG_HOME/matplotlib"


export CONDARC="$XDG_CONFIG_HOME/conda/condarc"
for dir in "$PNPM_HOME" "$BUN_INSTALL/bin" "$HOME/.local/bin"; do
  case ":$PATH:" in *":$dir:"*) ;; *) PATH="$dir:$PATH" ;; esac
done
unset dir
export PATH
