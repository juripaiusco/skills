---
name: "claude-code-openrouter"
description: "Configura Claude Code (e Agent SDK / GitHub Action) per usare i modelli Claude tramite OpenRouter invece dell'account Anthropic: variabili d'ambiente, modelli, Fast Mode, statusline dei costi e risoluzione problemi."
---

# Claude Code con OpenRouter

Fonte: tutorial ufficiale OpenRouter, https://openrouter.ai/blog/tutorials/claude-code-openrouter/ (letto a dicembre 2026). Se qualcosa non torna, ricontrolla la pagina: modelli e prezzi cambiano.

## Quando usarla
- L'utente vuole far girare Claude Code, l'Agent SDK o la GitHub Action `claude-code-action` pagando a consumo con crediti OpenRouter.
- Errori "model not found", autenticazione che torna su Anthropic, dubbi su `/status` dopo aver configurato OpenRouter.

## Cosa serve
- Account OpenRouter con crediti e una API key (inizia con `sk-or-`). Non serve un abbonamento Anthropic.
- Niente proxy locale, Docker o porte: OpenRouter espone un endpoint compatibile con l'API Anthropic. Il vecchio `claude-code-router` non serve più.

## 1. Variabili d'ambiente

Globale, in `~/.zshrc` o `~/.bashrc`:

```bash
export OPENROUTER_API_KEY="sk-or-..."
export ANTHROPIC_BASE_URL="https://openrouter.ai/api"
export ANTHROPIC_AUTH_TOKEN="$OPENROUTER_API_KEY"
export ANTHROPIC_API_KEY=""   # stringa VUOTA, non unset

# Facoltativo: slot dei modelli
export ANTHROPIC_DEFAULT_OPUS_MODEL="~anthropic/claude-opus-latest"
export ANTHROPIC_DEFAULT_SONNET_MODEL="~anthropic/claude-sonnet-latest"
export ANTHROPIC_DEFAULT_HAIKU_MODEL="~anthropic/claude-haiku-latest"
export CLAUDE_CODE_SUBAGENT_MODEL="~anthropic/claude-opus-latest"
```

Solo per un progetto: stessi valori nel blocco `env` di `.claude/settings.local.json` nella root del progetto (tenerlo fuori da git, contiene la chiave):

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://openrouter.ai/api",
    "ANTHROPIC_AUTH_TOKEN": "sk-or-...",
    "ANTHROPIC_API_KEY": "",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "~anthropic/claude-sonnet-latest"
  }
}
```

Non usare un file `.env`: l'installer nativo di Claude Code non lo legge.

## 2. Logout e verifica
1. Se in passato hai fatto login con un account Anthropic, dentro Claude Code esegui `/logout` una volta e riavvia. Il login in cache ha la precedenza sulle variabili e causa errori "model not found".
2. Esegui `/status`: deve mostrare `Auth token: ANTHROPIC_AUTH_TOKEN` e `Anthropic base URL: https://openrouter.ai/api`.
3. Apri https://openrouter.ai/activity: le richieste compaiono entro pochi secondi.

## 3. Modelli
- Gli alias `~anthropic/claude-<famiglia>-latest` puntano sempre all'ultimo modello della famiglia.
- Ripartizione suggerita: Opus per architettura e ragionamento lungo, Sonnet per il codice di tutti i giorni, Haiku per trasformazioni rapide e classificazioni.
- Usa solo modelli Anthropic: modelli di altri vendor non sono supportati su questo endpoint.
- Per la massima compatibilità imposta Anthropic first-party come provider prioritario nelle impostazioni di provider selection di OpenRouter.
- Failover: se un provider Anthropic va in rate limit o dà 529 (overloaded), OpenRouter instrada lo stesso modello su un altro provider. Paghi solo la chiamata che va a buon fine.
- Passano regolarmente thinking, tool use nativo, streaming e contesto multi-turno.

## 4. Fast Mode (facoltativo)
- `export CLAUDE_CODE_SKIP_FAST_MODE_ORG_CHECK=1` (serve Claude Code v2.1.96 o successivo), poi `/fast` dentro Claude Code.
- Output fino a 2,5 volte più veloce, a prezzo premium; solo su Opus 4.6, 4.7 e 4.8 e solo con provider Anthropic first-party.
- Su un modello non supportato il parametro viene ignorato e la richiesta va a velocità e prezzo standard.
- Controlla le tariffe Opus sulla pagina prezzi prima di usarla in produzione.

## 5. Statusline con il costo in tempo reale
Prendi lo script `statusline.sh` dalla cartella `claude-code` del repo `openrouter-examples` e aggiungi in `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "/percorso/statusline.sh"
  }
}
```

Mostra provider, modello, costo progressivo e sconto da cache.

## 6. GitHub Action (CI)

```yaml
- name: Run Claude Code
  uses: anthropics/claude-code-action@v1
  with:
    anthropic_api_key: ${{ secrets.OPENROUTER_API_KEY }}
  env:
    ANTHROPIC_BASE_URL: https://openrouter.ai/api
```

## 7. Agent SDK
L'Agent SDK usa il runtime di Claude Code: le stesse tre variabili (`ANTHROPIC_BASE_URL`, `ANTHROPIC_AUTH_TOKEN`, `ANTHROPIC_API_KEY=""`) lo instradano su OpenRouter.

## Risoluzione problemi
| Sintomo | Causa / soluzione |
|---|---|
| Model not found | `/logout` e riavvio; verifica che `ANTHROPIC_API_KEY` sia stringa vuota |
| Autenticazione torna su Anthropic | `ANTHROPIC_API_KEY=""` va impostata esplicitamente, non lasciata non definita |
| Interruzioni per rate limit o errori 529 | Il failover è automatico; se persiste, controlla crediti e provider prioritario |
| Nessuna richiesta in Activity | Variabili non caricate: riapri il terminale o controlla il blocco `env` del progetto |

## Costi e privacy
- Nessun ricarico sui token: paghi la tariffa del provider. L'acquisto di crediti ha una commissione del 5,5% (minimo 0,80 $).
- Modelli gratuiti: 50 richieste al giorno, 1.000 dopo aver caricato 10 $ di crediti; contesto più piccolo dei modelli Anthropic a pagamento.
- Di default OpenRouter conserva solo metadati (es. conteggio token), non prompt e risposte. Il logging dei contenuti è opt-in; un opt-in separato dà l'1% di sconto in cambio dell'uso dei dati.

## Come procedere quando l'utente chiede di configurarlo
1. Chiedi se lo vuole globale (shell) o per un solo progetto (`.claude/settings.local.json`).
2. Non scrivere la API key in file tracciati da git; suggerisci `.gitignore` per `settings.local.json`.
3. Dai i comandi, poi fai eseguire `/logout`, riavvio e `/status`, e il controllo su openrouter.ai/activity.
