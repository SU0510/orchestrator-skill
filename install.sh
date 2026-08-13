#!/usr/bin/env bash
set -euo pipefail

command -v node >/dev/null 2>&1 || {
  echo "Node.js 18+ is required. Install it first, then rerun this script." >&2
  exit 1
}

USER_HOME="${HOME:-$USERPROFILE}"
INSTALL_DIR="$USER_HOME/.codex/orchestrator-skill"
BIN_DIR="$USER_HOME/.local/bin"

echo "Downloading orchestrator-skill from the npm registry..."
LATEST="$(curl -fsSL https://registry.npmjs.org/orchestrator-skill | python3 -c 'import sys,json; print(json.load(sys.stdin)["dist-tags"]["latest"])' 2>/dev/null || echo "1.3.5")"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
curl -fsSL "https://registry.npmjs.org/orchestrator-skill/-/orchestrator-skill-${LATEST}.tgz" -o "$TMP/pkg.tgz"
tar -xzf "$TMP/pkg.tgz" -C "$TMP"

mkdir -p "$INSTALL_DIR" "$BIN_DIR"
rm -rf "$INSTALL_DIR/package"
cp -R "$TMP/package" "$INSTALL_DIR/package"

cat > "$BIN_DIR/orchestrator-skill" <<EOF
#!/usr/bin/env bash
exec node "$INSTALL_DIR/package/install.js" "\$@"
EOF
chmod +x "$BIN_DIR/orchestrator-skill"

if ! echo ":$PATH:" | grep -q ":$BIN_DIR:"; then
  rc_file=""
  case "${SHELL:-}" in
    *zsh*) rc_file="$USER_HOME/.zshrc" ;;
    *bash*) rc_file="$USER_HOME/.bashrc" ;;
  esac
  if [[ -n "$rc_file" ]]; then
    echo "export PATH=\"$BIN_DIR:\$PATH\"" >> "$rc_file"
    echo "Added $BIN_DIR to PATH in $rc_file. Open a new shell or run: export PATH=\"$BIN_DIR:\$PATH\""
  fi
fi

node "$INSTALL_DIR/package/install.js" install

echo
echo "Next: run  orchestrator-skill init-agent  to configure your worker."
echo "Then run:  orchestrator-skill check"
