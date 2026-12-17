#!/usr/bin/env bash
# Installer: skill openrouter-orchestrator per Claude Code
#   curl -fsSL https://raw.githubusercontent.com/juripaiusco/skills/main/skills/openrouter-orchestrator/scripts/install.sh | bash
# Opzioni (con "bash -s --"): --uninstall
# Claude Code resta sul tuo account Claude: qui si salva solo la key OpenRouter per lo script or.py.
set -euo pipefail

REPO_RAW="${REPO_RAW:-https://raw.githubusercontent.com/juripaiusco/skills/main}"
SKILL="openrouter-orchestrator"
SKILL_DIR="$HOME/.claude/skills/$SKILL"
CONF_DIR="$HOME/.config/openrouter-orchestrator"
BIN="$HOME/.local/bin/or"

say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()  { printf '\033[1;32m ✓\033[0m %s\n' "$*"; }
warn(){ printf '\033[1;33m !\033[0m %s\n' "$*"; }

if [ "${1:-}" = "--uninstall" ]; then
  rm -rf "$SKILL_DIR" "$BIN"
  ok "Skill e comando 'or' rimossi. Config, key e log restano in $CONF_DIR (cancellali a mano se vuoi)."
  exit 0
fi

command -v python3 >/dev/null || { echo "Serve python3"; exit 1; }
command -v curl >/dev/null || { echo "Serve curl"; exit 1; }

# Avviso se Claude Code è stato dirottato su OpenRouter (setup precedente)
if grep -qs 'openrouter.ai/api' "$HOME/.claude/settings.json" || grep -qs 'ANTHROPIC_BASE_URL=.*openrouter' "$HOME/.zshrc" "$HOME/.bashrc" 2>/dev/null; then
  warn "Claude Code risulta configurato per passare da OpenRouter (ANTHROPIC_BASE_URL)."
  warn "Per usare il tuo account Claude come orchestratore rimuovi quella configurazione:"
  warn "  curl -fsSL $REPO_RAW/skills/claude-code-openrouter/scripts/install.sh | bash -s -- --uninstall"
fi

fetch() {
  local here; here="$(cd "$(dirname "${BASH_SOURCE[0]:-.}")" 2>/dev/null && pwd || true)"
  local local_file="$here/../../../$1"
  if [ -n "$here" ] && [ -f "$local_file" ]; then cp "$local_file" "$2"; else curl -fsSL "$REPO_RAW/$1" -o "$2"; fi
}

say "Installo la skill in $SKILL_DIR"
mkdir -p "$SKILL_DIR/scripts"
fetch "skills/$SKILL/SKILL.md" "$SKILL_DIR/SKILL.md"
fetch "skills/$SKILL/scripts/or.py" "$SKILL_DIR/scripts/or.py"
fetch "skills/$SKILL/scripts/install.sh" "$SKILL_DIR/scripts/install.sh"
chmod +x "$SKILL_DIR/scripts/"*
mkdir -p "$(dirname "$BIN")"; ln -sf "$SKILL_DIR/scripts/or.py" "$BIN"
ok "Skill installata; comando breve: or (in ~/.local/bin)"
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) warn "~/.local/bin non è nel PATH: Claude userà il percorso completo dello script";; esac

mkdir -p "$CONF_DIR"; chmod 700 "$CONF_DIR"
if [ -s "$CONF_DIR/key" ]; then
  ok "Key OpenRouter già presente in $CONF_DIR/key"
else
  KEY="${OPENROUTER_API_KEY:-}"
  if [ -z "$KEY" ] && [ -r /dev/tty ]; then read -r -s -p "OpenRouter API key (sk-or-..., invio per saltare): " KEY </dev/tty || true; echo; fi
  if [ -n "$KEY" ]; then
    [[ "$KEY" == sk-or-* ]] || warn "La key non inizia con sk-or-"
    umask 077; printf '%s' "$KEY" > "$CONF_DIR/key"
    ok "Key salvata in $CONF_DIR/key (permessi 600)"
  else
    warn "Nessuna key: salvala dopo in $CONF_DIR/key"
  fi
fi

python3 "$SKILL_DIR/scripts/or.py" --aliases >/dev/null && ok "Config creata in $CONF_DIR/config.json"
if [ -s "$CONF_DIR/key" ] && python3 "$SKILL_DIR/scripts/or.py" --credits 2>/dev/null; then ok "Collegamento a OpenRouter riuscito"
else warn "Non riesco a contattare OpenRouter ora: prova dopo con 'or --credits'"; fi

echo
say "Fatto. In Claude Code (CLI o estensione VS Code) chiedi per esempio:"
echo "  \"Fai fare la review di questo diff a Gemini e dimmi cosa ne pensi\""
echo "  Costi: or --stats   Credito: or --credits   Modelli: or --models gpt"
