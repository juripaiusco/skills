# skills

Raccolta di skill per agenti AI (Claude Code, Claude, ChatGPT, Codex, GitHub Copilot) nel formato aperto [Agent Skills](https://agentskills.io): ogni skill è una cartella con un file `SKILL.md`.

## Skill disponibili

| Skill | A cosa serve |
|---|---|
| [human-writing](skills/human-writing/SKILL.md) | Scrive e rivede email, post, articoli e documenti togliendo i tic tipici dei testi generati da AI, senza cambiare fatti, fonti e voce dell'autore. Basata su [Wikipedia: Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing). |
| [get-more-perspectives](skills/get-more-perspectives/SKILL.md) | Mette alla prova una decisione con un panel virtuale di 5 consulenti (Operator, Skeptic, Visionary, Customer Advocate, Finance Mind): prima raccomandazione, voti e condizione chiave, poi la posizione di ciascuno. Adattata da una skill di Gemini. |
| [openrouter-orchestrator](skills/openrouter-orchestrator/SKILL.md) | Claude Code, sul tuo account Claude, fa da orchestratore e delega compiti ad altri modelli (GPT, Gemini, Qwen, DeepSeek...) tramite OpenRouter, con controllo dei costi per modello. Installer: `curl -fsSL https://raw.githubusercontent.com/juripaiusco/skills/main/skills/openrouter-orchestrator/scripts/install.sh \| bash` |
| [claude-code-openrouter](skills/claude-code-openrouter/SKILL.md) | Fa girare Claude stesso tramite OpenRouter, al posto dell'account Claude (alternativa a openrouter-orchestrator, non da usare insieme). Configura Claude Code, Agent SDK e GitHub Action per usare i modelli Claude tramite OpenRouter: variabili d'ambiente, modelli, Fast Mode, statusline dei costi e risoluzione problemi. Basata sul [tutorial OpenRouter](https://openrouter.ai/blog/tutorials/claude-code-openrouter/). |

## Installazione

### Claude Code (plugin, aggiornabile)

Dentro Claude Code:

```
/plugin marketplace add juripaiusco/skills
/plugin install juri-skills@juripaiusco-skills
```

Per aggiornare dopo un push:

```
/plugin marketplace update juripaiusco-skills
```

Installate come plugin, le skill si richiamano con il prefisso del plugin, per esempio `/juri-skills:human-writing`.

### Con la CLI `skills` (Claude Code, Codex, Cursor e altri)

```bash
npx skills add juripaiusco/skills                        # tutte
npx skills add juripaiusco/skills --skill human-writing  # una sola
```

Per aggiornare si rilancia lo stesso comando.

### Claude Code + OpenRouter (installer)

```bash
curl -fsSL https://raw.githubusercontent.com/juripaiusco/skills/main/skills/claude-code-openrouter/scripts/install.sh | bash
```

Installa la skill `claude-code-openrouter`, la statusline dei costi e le variabili OpenRouter. Dettagli nella [skill](skills/claude-code-openrouter/SKILL.md).

### Manuale

Copia la cartella della skill nella cartella prevista dallo strumento:

| Strumento | Cartella |
|---|---|
| Claude Code (tutti i progetti) | `~/.claude/skills/` |
| Claude Code (un progetto) | `.claude/skills/` |
| Codex | `.agents/skills/` |
| GitHub Copilot | `.github/skills/` |

```bash
git clone https://github.com/juripaiusco/skills.git
cp -r skills/skills/human-writing ~/.claude/skills/
```

### App Claude e ChatGPT

Comprimi la cartella della skill in uno zip (con `SKILL.md` al primo livello della cartella) e caricala dalla sezione skill dell'app.

### API

Il contenuto di `SKILL.md`, senza il frontmatter, si può passare come istruzioni di sistema (`instructions` nella Responses API di OpenAI, `system` nell'API di Anthropic).

## Struttura

```
.claude-plugin/
  plugin.json        # manifest del plugin Claude Code
  marketplace.json   # rende il repo installabile con /plugin marketplace add
skills/
  <nome-skill>/
    SKILL.md         # obbligatorio: frontmatter (name, description) + istruzioni
    scripts/         # facoltativo: codice eseguibile
    references/      # facoltativo: documenti di riferimento
    assets/          # facoltativo: template e risorse
```

## Aggiungere una skill

1. Crea `skills/<nome-skill>/SKILL.md` con `name` uguale al nome della cartella e una `description` che dica subito quando usarla.
2. Aggiungi una riga alla tabella "Skill disponibili".
3. Fai commit e push su `main`.

La versione in `.claude-plugin/plugin.json` si aggiorna da sola: a ogni push che modifica `skills/`, la GitHub Action `bump-version` alza il numero di patch (es. `1.0.0` → `1.0.1`) e fa un commit. Se vuoi un salto diverso (es. `1.1.0` per una skill nuova), cambia tu `version` nello stesso push e l'Action non la tocca.

Dopo ogni push fai `git pull` prima di modificare di nuovo, perché il commit della versione arriva da GitHub.

## Licenza

MIT
