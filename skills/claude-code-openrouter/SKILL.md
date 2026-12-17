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

## Installazione rapida (un comando)

```bash
curl -fsSL https://raw.githubusercontent.com/juripaiusco/skills/main/skills/claude-code-openrouter/scripts/install.sh | bash
```

Installa la skill in `~/.claude/skills/`, la statusline (con backup di `settings.json`), `jq` se manca, chiede la API key OpenRouter e la scrive nel blocco `env` di `~/.claude/settings.json` (vale per CLI ed estensione VS Code), poi imposta `claudeCode.disableLoginPrompt` in VS Code. Opzioni dopo `| bash -s --`: `--shell` (variabili in `~/.zshrc`, solo CLI), `--project DIR` (variabili solo nel progetto, con `.gitignore`), `--no-env`, `--no-statusline`, `--uninstall`.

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

## 5. Monitoraggio: token, sub-agenti, spesa e contesto

Questa skill include `scripts/statusline.sh`, che mostra una riga così:

```
Sonnet | ctx 30% (61k/200k) | main 104k | sub 4k | sessione $0.43 | OR tot $12.80 (resto $37.20)
```

- `ctx`: contesto occupato rispetto alla finestra del modello (verde < 60%, giallo < 80%, rosso oltre: valuta `/compact`).
- `main`: token della conversazione principale (input + cache + output).
- `sub`: token consumati dai sub-agenti (letti dai loro transcript).
- `sessione`: costo della sessione calcolato da Claude Code. OpenRouter non applica ricarichi sui token, quindi è vicino alla spesa reale (escluse le commissioni sui crediti).
- `OR tot` / `resto`: speso reale sulla key e credito residuo (se la key ha un limite), da `GET https://openrouter.ai/api/v1/key`, aggiornato ogni 60 s.

Installazione (richiede `jq` e `curl`; su macOS `brew install jq`):

```bash
cp scripts/statusline.sh ~/.claude/statusline.sh && chmod +x ~/.claude/statusline.sh
```

In `~/.claude/settings.json`:

```json
{
  "statusLine": { "type": "command", "command": "~/.claude/statusline.sh" }
}
```

Lo script usa `OPENROUTER_API_KEY` (o `ANTHROPIC_AUTH_TOKEN`) solo per leggere l'utilizzo; non la stampa né la salva.

In alternativa c'è lo script ufficiale di OpenRouter (cartella `claude-code` del repo `openrouter-examples`): mostra provider, modello, costo e sconto da cache, ma non separa i sub-agenti.

### Estensione Claude Code per VS Code (pannello chat)
Differenze rispetto alla CLI (fonte: docs ufficiali code.claude.com, VS Code):
- **Variabili**: l'estensione non legge in modo affidabile `~/.zshrc`. Mettile nel blocco `env` di `~/.claude/settings.json`, condiviso da estensione e CLI (è il default dell'installer). In alternativa c'è l'impostazione VS Code `claudeCode.environmentVariables` (lista di `{name, value}`).
- **Login**: imposta `claudeCode.disableLoginPrompt: true` nelle impostazioni utente di VS Code, altrimenti il pannello chiede di accedere ad Anthropic. Il login è condiviso con la CLI: se ne avevi uno, `/` > Sign out.
- **Verifica**: `/` > Status nel pannello.
- **Statusline**: è una funzione della CLI; nel pannello non compare. Al suo posto:
  - indicatore del contesto nel prompt box: appare oltre la soglia `claudeCode.contextUsageThreshold` (default 50%; abbassala per vederlo prima), cliccandolo puoi fare Compact;
  - `/usage`: con un provider di terze parti mostra costo e token della sessione;
  - sub-agenti e task in background si seguono dal pannello; il dettaglio per richiesta e modello (anche dei sub-agenti) è su https://openrouter.ai/activity.
- **Statusline completa (token main/sub, spesa OpenRouter)**: apri `claude` nel terminale integrato di VS Code, che si collega da solo all'estensione (diff nell'editor, diagnostica). Con `claudeCode.useTerminal: true` l'icona Claude apre direttamente il terminale. Serve la CLI standalone installata.
- Su provider terzi non ci sono barre di utilizzo del piano, dettatura vocale e ripresa delle sessioni cloud.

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
