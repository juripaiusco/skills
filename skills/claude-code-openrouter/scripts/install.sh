#!/usr/bin/env bash
# Installer: Claude Code + OpenRouter (skill, statusline, variabili d'ambiente)
#
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/juripaiusco/skills/main/skills/claude-code-openrouter/scripts/install.sh | bash
#
# Opzioni (dopo "bash -s --" se via curl):
#   --project DIR   configura OpenRouter solo per il progetto DIR (.claude/settings.local.json) invece che nella shell
#   --no-env        non toccare variabili/chiave (installa solo skill e statusline)
#   --no-statusline non installare la statusline
#   --uninstall     rimuove skill, statusline e blocco nella shell
set -euo pipefail

REPO_RAW="${REPO_RAW:-https://raw.githubusercontent.com/juripaiusco/skills/main}"
SKILL="claude-code-openrouter"
CLAUDE_DIR="$HOME/.claude"
SKILL_DIR="$CLAUDE_DIR/skills/$SKILL"
SETTINGS="$CLAUDE_DIR/settings.json"
STATUSLINE="$CLAUDE_DIR/statusline-openrouter.sh"
MARK_START="# >>> claude-code-openrouter >>>"
MARK_END="# <<< claude-code-openrouter <<<"

PROJECT=""; DO_ENV=1; DO_STATUS=1; UNINSTALL=0
while [ $# -gt 0 ]; do
  case "$1" in
    --project) PROJECT="$2"; shift 2 ;;
    --no-env) DO_ENV=0; shift ;;
    --no-statusline) DO_STATUS=0; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    *) echo "Opzione sconosciuta: $1"; exit 1 ;;
  esac
done

say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()  { printf '\033[1;32m ✓\033[0m %s\n' "$*"; }
warn(){ printf '\033[1;33m !\033[0m %s\n' "$*"; }

# Lettura da terminale anche quando lo script arriva da "curl | bash"
ask() { local p="$1" v=""; if [ -r /dev/tty ]; then read -r -p "$p" v </dev/tty || true; fi; echo "$v"; }
ask_secret() { local p="$1" v=""; if [ -r /dev/tty ]; then read -r -s -p "$p" v </dev/tty || true; echo >&2; fi; echo "$v"; }

case "${SHELL:-}" in */zsh) RC="$HOME/.zshrc" ;; */bash) RC="$HOME/.bashrc" ;; *) RC="$HOME/.profile" ;; esac

remove_rc_block() {
  [ -f "$RC" ] || return 0
  awk -v s="$MARK_START" -v e="$MARK_END" '$0==s{skip=1;next} $0==e{skip=0;next} !skip' "$RC" > "$RC.tmp" && mv "$RC.tmp" "$RC"
}

fetch() { # fetch <path nel repo> <destinazione>; usa copia locale se lo script gira dal repo clonato
  local here; here="$(cd "$(dirname "${BASH_SOURCE[0]:-.}")" 2>/dev/null && pwd || true)"
  local local_file="$here/../../../$1"
  if [ -n "$here" ] && [ -f "$local_file" ]; then cp "$local_file" "$2"; else curl -fsSL "$REPO_RAW/$1" -o "$2"; fi
}

# ---------- Disinstallazione
if [ "$UNINSTALL" = 1 ]; then
  rm -rf "$SKILL_DIR" "$STATUSLINE"; ok "Skill e statusline rimosse"
  if [ -f "$SETTINGS" ] && command -v jq >/dev/null; then
    jq --arg c "$STATUSLINE" 'if .statusLine.command==$c then del(.statusLine) else . end' "$SETTINGS" > "$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"
    ok "statusLine tolta da $SETTINGS"
  fi
  remove_rc_block; ok "Blocco rimosso da $RC (riapri il terminale)"
  exit 0
fi

# ---------- 1. Dipendenze
say "Controllo dipendenze"
command -v curl >/dev/null || { echo "Serve curl"; exit 1; }
if ! command -v jq >/dev/null; then
  if command -v brew >/dev/null; then brew install jq
  elif command -v apt-get >/dev/null; then sudo apt-get install -y jq
  else echo "Installa jq e rilancia"; exit 1; fi
fi
ok "curl e jq presenti"
command -v claude >/dev/null && ok "Claude Code: $(claude --version 2>/dev/null | head -1)" || warn "Comando 'claude' non trovato: installa Claude Code prima di usarlo"

# ---------- 2. Skill
say "Installo la skill in $SKILL_DIR"
mkdir -p "$SKILL_DIR/scripts"
fetch "skills/$SKILL/SKILL.md" "$SKILL_DIR/SKILL.md"
fetch "skills/$SKILL/scripts/statusline.sh" "$SKILL_DIR/scripts/statusline.sh"
fetch "skills/$SKILL/scripts/install.sh" "$SKILL_DIR/scripts/install.sh"
chmod +x "$SKILL_DIR/scripts/"*.sh
ok "Skill installata"

# ---------- 3. Statusline
if [ "$DO_STATUS" = 1 ]; then
  say "Configuro la statusline"
  cp "$SKILL_DIR/scripts/statusline.sh" "$STATUSLINE"; chmod +x "$STATUSLINE"
  [ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
  cp "$SETTINGS" "$SETTINGS.bak.$(date +%Y%m%d%H%M%S)"
  old=$(jq -r '.statusLine.command // empty' "$SETTINGS")
  [ -n "$old" ] && [ "$old" != "$STATUSLINE" ] && warn "Sostituisco la statusline esistente ($old); backup in $SETTINGS.bak.*"
  jq --arg c "$STATUSLINE" '.statusLine={type:"command",command:$c}' "$SETTINGS" > "$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"
  ok "statusLine impostata in $SETTINGS"
fi

# ---------- 4. Variabili OpenRouter
if [ "$DO_ENV" = 1 ]; then
  KEY="${OPENROUTER_API_KEY:-}"
  if [ -z "$KEY" ]; then KEY=$(ask_secret "Incolla la tua OpenRouter API key (sk-or-..., invio per saltare): "); fi
  if [ -z "$KEY" ]; then
    warn "Nessuna key: salto la configurazione delle variabili (rilancia quando ce l'hai)"
  else
    [[ "$KEY" == sk-or-* ]] || warn "La key non inizia con sk-or-: controlla che sia di OpenRouter"
    if [ -n "$PROJECT" ]; then
      say "Configuro OpenRouter solo per il progetto $PROJECT"
      P="$PROJECT/.claude/settings.local.json"; mkdir -p "$PROJECT/.claude"; [ -f "$P" ] || echo '{}' > "$P"
      jq --arg k "$KEY" '.env = ((.env // {}) + {
          ANTHROPIC_BASE_URL:"https://openrouter.ai/api", ANTHROPIC_AUTH_TOKEN:$k, OPENROUTER_API_KEY:$k, ANTHROPIC_API_KEY:"",
          ANTHROPIC_DEFAULT_OPUS_MODEL:"~anthropic/claude-opus-latest",
          ANTHROPIC_DEFAULT_SONNET_MODEL:"~anthropic/claude-sonnet-latest",
          ANTHROPIC_DEFAULT_HAIKU_MODEL:"~anthropic/claude-haiku-latest",
          CLAUDE_CODE_SUBAGENT_MODEL:"~anthropic/claude-opus-latest"})' "$P" > "$P.tmp" && mv "$P.tmp" "$P"
      chmod 600 "$P"
      if [ -d "$PROJECT/.git" ] && ! grep -qs 'settings.local.json' "$PROJECT/.gitignore"; then
        echo ".claude/settings.local.json" >> "$PROJECT/.gitignore"; ok "Aggiunto .claude/settings.local.json a .gitignore"
      fi
      ok "Variabili scritte in $P"
    else
      say "Scrivo le variabili in $RC"
      remove_rc_block
      cat >> "$RC" <<EOF
$MARK_START
export OPENROUTER_API_KEY="$KEY"
export ANTHROPIC_BASE_URL="https://openrouter.ai/api"
export ANTHROPIC_AUTH_TOKEN="\$OPENROUTER_API_KEY"
export ANTHROPIC_API_KEY=""
export ANTHROPIC_DEFAULT_OPUS_MODEL="~anthropic/claude-opus-latest"
export ANTHROPIC_DEFAULT_SONNET_MODEL="~anthropic/claude-sonnet-latest"
export ANTHROPIC_DEFAULT_HAIKU_MODEL="~anthropic/claude-haiku-latest"
export CLAUDE_CODE_SUBAGENT_MODEL="~anthropic/claude-opus-latest"
$MARK_END
EOF
      chmod 600 "$RC" 2>/dev/null || true
      ok "Variabili aggiunte a $RC"
    fi
    # Verifica key
    if r=$(curl -fsS -m 5 -H "Authorization: Bearer $KEY" https://openrouter.ai/api/v1/key 2>/dev/null); then
      ok "Key valida. Speso finora: \$$(echo "$r" | jq -r '.data.usage // 0')"
    else
      warn "Non riesco a verificare la key su OpenRouter (rete o key errata)"
    fi
  fi
fi

echo
say "Fatto. Prossimi passi:"
echo "  1. Riapri il terminale (o: source $RC). In VS Code chiudilo e riaprilo con 'code .' da terminale."
echo "  2. Avvia 'claude'; se in passato hai fatto login con Anthropic esegui /logout e riavvia."
echo "  3. /status deve mostrare 'Anthropic base URL: https://openrouter.ai/api'."
echo "  Disinstallare: bash $SKILL_DIR/scripts/install.sh --uninstall"
