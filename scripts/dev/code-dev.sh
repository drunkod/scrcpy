#!/usr/bin/env bash
set -euo pipefail
export VSCODE_SKIP_SHELL_ENV=1

# Prefer host bash for the integrated terminal
host_bash="/usr/bin/bash"
if [ ! -x "$host_bash" ]; then
  if [ -x /bin/bash ]; then
    host_bash="/bin/bash"
  else
    host_bash="$(command -v bash || true)"
  fi
fi

# Determine workspace directory
ws_dir="${VSCODE_WORKSPACE_DIR:-$PWD}"

cfg_dir="$ws_dir/.vscode"
settings="$cfg_dir/settings.json"
mkdir -p "$cfg_dir"

# Create settings only if missing (keeps your edits intact)
if [ ! -f "$settings" ]; then
  cat > "$settings" <<ENDJSON
{
  "terminal.integrated.profiles.linux": {
    "Host Bash": { "path": "$host_bash", "args": ["-l"] }
  },
  "terminal.integrated.defaultProfile.linux": "Host Bash"
}
ENDJSON
fi

# Launch VS Code
if command -v code >/dev/null 2>&1; then
  exec code --no-sandbox "$@"
elif command -v codium >/dev/null 2>&1; then
  exec codium "$@"
elif [ -x "$HOME/apps/vscode/code" ]; then
  exec "$HOME/apps/vscode/code" --no-sandbox "$@"
else
  echo "VS Code binary not found (code/codium or $HOME/apps/vscode/code)" >&2
  exit 1
fi
