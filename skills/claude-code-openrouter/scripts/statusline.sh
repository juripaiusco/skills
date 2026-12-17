#!/usr/bin/env bash
# Statusline Claude Code + OpenRouter
# Mostra: modello | contesto usato | token sessione principale | token sub-agenti | costo sessione | speso sulla key OpenRouter
# Requisiti: jq, curl. Config in ~/.claude/settings.json:
#   "statusLine": { "type": "command", "command": "~/.claude/statusline.sh" }

input=$(cat)
j() { echo "$input" | jq -r "$1" 2>/dev/null; }

model=$(j '.model.display_name // .model.id // "?"')
session_id=$(j '.session_id // ""')
transcript=$(j '.transcript_path // ""')
cost=$(j '.cost.total_cost_usd // 0')
ctx_size=$(j '.context_window.context_window_size // 200000')

human() { awk -v n="${1:-0}" 'BEGIN{ if(n>=1e6) printf "%.1fM",n/1e6; else if(n>=1e3) printf "%.0fk",n/1e3; else printf "%d",n }'; }

# Somma token (input + cache + output) dalle righe "usage" di uno o più file jsonl
sum_tokens() {
  [ $# -eq 0 ] && { echo 0; return; }
  cat "$@" 2>/dev/null | jq -s '[.[] | select(.type=="assistant") | .message.usage // empty
    | (.input_tokens//0)+(.cache_creation_input_tokens//0)+(.cache_read_input_tokens//0)+(.output_tokens//0)] | add // 0' 2>/dev/null || echo 0
}

# --- Contesto: dato nativo se presente, altrimenti ultimo messaggio del transcript
ctx_used=$(j '.context_window.current_usage | if . then (.input_tokens//0)+(.cache_creation_input_tokens//0)+(.cache_read_input_tokens//0) else empty end')
if [ -z "$ctx_used" ] && [ -f "$transcript" ]; then
  ctx_used=$(tail -n 200 "$transcript" | jq -s '[.[] | select(.type=="assistant" and (.isSidechain|not)) | .message.usage // empty] | last
    | if . then (.input_tokens//0)+(.cache_creation_input_tokens//0)+(.cache_read_input_tokens//0) else 0 end' 2>/dev/null)
fi
ctx_used=${ctx_used:-0}
ctx_pct=$(awk -v u="$ctx_used" -v s="$ctx_size" 'BEGIN{ printf "%d", (s>0? u*100/s : 0) }')
if   [ "$ctx_pct" -ge 80 ]; then c=$'\e[31m'; elif [ "$ctx_pct" -ge 60 ]; then c=$'\e[33m'; else c=$'\e[32m'; fi
r=$'\e[0m'

# --- Token sessione principale e sub-agenti
main_tok=0; sub_tok=0
if [ -f "$transcript" ]; then
  main_tok=$(jq -s '[.[] | select(.type=="assistant" and (.isSidechain|not)) | .message.usage // empty
    | (.input_tokens//0)+(.cache_creation_input_tokens//0)+(.cache_read_input_tokens//0)+(.output_tokens//0)] | add // 0' "$transcript" 2>/dev/null || echo 0)
  # Versioni recenti: un jsonl per sub-agente in <cartella progetto>/<session_id>/subagents/
  subdir="$(dirname "$transcript")/$session_id/subagents"
  shopt -s nullglob; subs=("$subdir"/*.jsonl); shopt -u nullglob
  if [ ${#subs[@]} -gt 0 ]; then
    sub_tok=$(sum_tokens "${subs[@]}")
  else
    # Versioni vecchie: sub-agenti come righe isSidechain nel transcript principale
    sub_tok=$(jq -s '[.[] | select(.type=="assistant" and .isSidechain) | .message.usage // empty
      | (.input_tokens//0)+(.cache_creation_input_tokens//0)+(.cache_read_input_tokens//0)+(.output_tokens//0)] | add // 0' "$transcript" 2>/dev/null || echo 0)
  fi
fi

# --- Speso reale sulla key OpenRouter (cache 60s per non chiamare l'API a ogni refresh)
or_part=""
key="${OPENROUTER_API_KEY:-$ANTHROPIC_AUTH_TOKEN}"
if [[ "$key" == sk-or-* ]]; then
  cache="${TMPDIR:-/tmp}/or_usage_${USER}.json"
  if [ ! -f "$cache" ] || [ $(( $(date +%s) - $(stat -f %m "$cache" 2>/dev/null || stat -c %Y "$cache") )) -gt 60 ]; then
    curl -s -m 3 -H "Authorization: Bearer $key" https://openrouter.ai/api/v1/key > "$cache.tmp" && mv "$cache.tmp" "$cache"
  fi
  usage=$(jq -r '.data.usage // empty' "$cache" 2>/dev/null)
  limit=$(jq -r '.data.limit_remaining // empty' "$cache" 2>/dev/null)
  [ -n "$usage" ] && or_part=$(printf " | OR tot \$%.2f" "$usage")
  [ -n "$limit" ] && or_part+=$(printf " (resto \$%.2f)" "$limit")
fi

printf "%s | ctx %s%s%%%s (%s/%s) | main %s | sub %s | sessione \$%.2f%s\n" \
  "$model" "$c" "$ctx_pct" "$r" "$(human "$ctx_used")" "$(human "$ctx_size")" \
  "$(human "$main_tok")" "$(human "$sub_tok")" "$cost" "$or_part"
