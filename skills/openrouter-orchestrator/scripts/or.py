#!/usr/bin/env python3
"""or.py - Claude Code delega un compito a un altro modello tramite OpenRouter.

Solo libreria standard Python 3.8+. Claude Code resta sul tuo account Claude:
questo script usa OpenRouter SOLO per le chiamate delegate.

Esempi:
  or.py -m coder "Scrivi una funzione PHP che ..."
  or.py -m reasoner -f app/Models/User.php -f routes/web.php "Trova bug di sicurezza"
  git diff | or.py -m reviewer "Fai code review di questo diff"
  or.py -m cheap --json "Classifica: ..."        # risposta + metadati in JSON
  or.py --aliases                                 # alias configurati
  or.py --models gemini                           # cerca id modelli su OpenRouter
  or.py --stats                                   # spesa per modello (log locale)
  or.py --credits                                 # speso e credito residuo sulla key
"""
import argparse, json, os, sys, time, urllib.request, urllib.error
from pathlib import Path

BASE = os.environ.get("OPENROUTER_BASE_URL", "https://openrouter.ai/api/v1")
CONF_DIR = Path(os.environ.get("OR_ORCH_HOME", Path.home() / ".config" / "openrouter-orchestrator"))
CONF = CONF_DIR / "config.json"
LOG = CONF_DIR / "usage.jsonl"
MAX_FILE_BYTES = 400_000

DEFAULT_CONF = {
    "_note": "Alias -> id modello OpenRouter. Verifica gli id con: or.py --models <testo>",
    "aliases": {
        "coder": "qwen/qwen3-coder",
        "reasoner": "openai/gpt-5",
        "reviewer": "google/gemini-2.5-pro",
        "long": "google/gemini-2.5-pro",
        "cheap": "deepseek/deepseek-chat",
        "fast": "google/gemini-2.5-flash",
        "auto": "openrouter/auto"
    },
    "default_max_tokens": 4000,
    "max_cost_per_call_usd": 0.50,
    "timeout_s": 300
}


def die(msg, code=1):
    print(f"or.py: {msg}", file=sys.stderr)
    sys.exit(code)


def load_conf():
    if not CONF.exists():
        CONF_DIR.mkdir(parents=True, exist_ok=True)
        CONF.write_text(json.dumps(DEFAULT_CONF, indent=2))
    try:
        c = json.loads(CONF.read_text())
    except Exception as e:
        die(f"config non valida ({CONF}): {e}")
    return {**DEFAULT_CONF, **c}


def api_key():
    k = os.environ.get("OPENROUTER_API_KEY", "").strip()
    if not k:
        f = CONF_DIR / "key"
        if f.exists():
            k = f.read_text().strip()
    if not k:
        die("manca la key: imposta OPENROUTER_API_KEY o scrivila in " + str(CONF_DIR / "key"), 2)
    return k


def call(path, payload=None, timeout=60):
    req = urllib.request.Request(BASE + path, method="POST" if payload is not None else "GET")
    req.add_header("Authorization", "Bearer " + api_key())
    req.add_header("Content-Type", "application/json")
    req.add_header("HTTP-Referer", "https://github.com/juripaiusco/skills")
    req.add_header("X-Title", "Claude Code orchestrator")
    data = json.dumps(payload).encode() if payload is not None else None
    try:
        with urllib.request.urlopen(req, data, timeout=timeout) as r:
            return json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        body = e.read().decode(errors="replace")[:800]
        die(f"HTTP {e.code} da OpenRouter: {body}", 3)
    except urllib.error.URLError as e:
        die(f"rete: {e.reason}", 3)


def read_files(paths):
    parts = []
    for p in paths:
        fp = Path(p)
        if not fp.is_file():
            die(f"file non trovato: {p}")
        raw = fp.read_bytes()
        if len(raw) > MAX_FILE_BYTES:
            die(f"file troppo grande ({len(raw)} byte): {p}. Passane un estratto.")
        parts.append(f"<file path=\"{p}\">\n{raw.decode(errors='replace')}\n</file>")
    return "\n\n".join(parts)


def read_stdin():
    """Legge stdin solo se arriva davvero qualcosa (pipe o file), senza bloccarsi
    quando lo script gira in un ambiente con stdin aperto ma vuoto (es. agenti)."""
    import select, stat
    try:
        mode = os.fstat(sys.stdin.fileno()).st_mode
    except (OSError, ValueError):
        return ""
    if stat.S_ISREG(mode):
        return sys.stdin.read()
    if stat.S_ISFIFO(mode) or stat.S_ISSOCK(mode):
        ready, _, _ = select.select([sys.stdin], [], [], 2.0)
        return sys.stdin.read() if ready else ""
    return ""


def log_usage(rec):
    CONF_DIR.mkdir(parents=True, exist_ok=True)
    with LOG.open("a") as f:
        f.write(json.dumps(rec) + "\n")


def cmd_stats(days):
    if not LOG.exists():
        print("Nessuna chiamata registrata.")
        return
    since = time.time() - days * 86400
    agg, tot = {}, [0, 0, 0, 0.0]
    for line in LOG.read_text().splitlines():
        try:
            r = json.loads(line)
        except Exception:
            continue
        if r.get("ts", 0) < since:
            continue
        a = agg.setdefault(r.get("model", "?"), [0, 0, 0, 0.0])
        for t in (a, tot):
            t[0] += 1; t[1] += r.get("prompt_tokens", 0); t[2] += r.get("completion_tokens", 0); t[3] += r.get("cost", 0) or 0
    print(f"Ultimi {days} giorni (log: {LOG})")
    print(f"{'modello':40} {'chiamate':>8} {'tok in':>10} {'tok out':>10} {'costo $':>9}")
    for m, a in sorted(agg.items(), key=lambda x: -x[1][3]):
        print(f"{m[:40]:40} {a[0]:>8} {a[1]:>10} {a[2]:>10} {a[3]:>9.4f}")
    print(f"{'TOTALE':40} {tot[0]:>8} {tot[1]:>10} {tot[2]:>10} {tot[3]:>9.4f}")


def main():
    ap = argparse.ArgumentParser(description="Delega un compito a un modello via OpenRouter")
    ap.add_argument("prompt", nargs="*", help="istruzioni (stdin viene aggiunto come contesto)")
    ap.add_argument("-m", "--model", default="auto", help="alias o id OpenRouter (es. openai/gpt-5)")
    ap.add_argument("-s", "--system", help="prompt di sistema")
    ap.add_argument("-f", "--file", action="append", default=[], help="file da allegare (ripetibile)")
    ap.add_argument("-t", "--max-tokens", type=int)
    ap.add_argument("--temperature", type=float)
    ap.add_argument("--reasoning", choices=["low", "medium", "high"], help="sforzo di ragionamento, se il modello lo supporta")
    ap.add_argument("--max-cost", type=float, help="soglia $ oltre la quale avvisare (default da config)")
    ap.add_argument("--label", default="", help="etichetta nel log (es. nome progetto)")
    ap.add_argument("--json", action="store_true", help="output JSON con testo e metadati")
    ap.add_argument("--aliases", action="store_true")
    ap.add_argument("--models", nargs="?", const="", metavar="FILTRO")
    ap.add_argument("--stats", nargs="?", const=30, type=int, metavar="GIORNI")
    ap.add_argument("--credits", action="store_true")
    a = ap.parse_args()
    conf = load_conf()

    if a.aliases:
        for k, v in conf["aliases"].items():
            print(f"{k:10} -> {v}")
        print(f"(modifica in {CONF})")
        return
    if a.stats is not None:
        return cmd_stats(a.stats)
    if a.credits:
        d = call("/key").get("data", {})
        print(f"Speso sulla key: ${d.get('usage', 0):.4f}")
        if d.get("limit") is not None:
            print(f"Limite: ${d['limit']:.2f}  residuo: ${d.get('limit_remaining', 0):.2f}")
        return
    if a.models is not None:
        data = call("/models").get("data", [])
        q = a.models.lower()
        for m in sorted(data, key=lambda m: m["id"]):
            if q in m["id"].lower() or q in m.get("name", "").lower():
                p = m.get("pricing", {})
                pi = float(p.get("prompt", 0)) * 1e6
                po = float(p.get("completion", 0)) * 1e6
                print(f"{m['id']:50} ctx {m.get('context_length', 0):>8}  ${pi:.2f}/${po:.2f} per M")
        return

    model = conf["aliases"].get(a.model, a.model)
    instructions = " ".join(a.prompt).strip()
    stdin = read_stdin()
    if not instructions and not stdin.strip():
        die("nessun prompt: passalo come argomento o via stdin")
    user = instructions
    if a.file:
        user += "\n\n" + read_files(a.file)
    if stdin.strip():
        user += "\n\n<stdin>\n" + stdin + "\n</stdin>"

    msgs = []
    if a.system:
        msgs.append({"role": "system", "content": a.system})
    msgs.append({"role": "user", "content": user})
    payload = {"model": model, "messages": msgs, "max_tokens": a.max_tokens or conf["default_max_tokens"],
               "usage": {"include": True}}
    if a.temperature is not None:
        payload["temperature"] = a.temperature
    if a.reasoning:
        payload["reasoning"] = {"effort": a.reasoning}

    t0 = time.time()
    r = call("/chat/completions", payload, timeout=conf["timeout_s"])
    if "error" in r:
        die(f"errore OpenRouter: {json.dumps(r['error'])[:800]}", 3)
    choice = (r.get("choices") or [{}])[0]
    text = (choice.get("message") or {}).get("content") or ""
    u = r.get("usage") or {}
    rec = {"ts": int(t0), "model": r.get("model", model), "alias": a.model, "label": a.label,
           "prompt_tokens": u.get("prompt_tokens", 0), "completion_tokens": u.get("completion_tokens", 0),
           "cost": u.get("cost", 0), "seconds": round(time.time() - t0, 1),
           "finish": choice.get("finish_reason"), "id": r.get("id")}
    log_usage(rec)

    limit = a.max_cost if a.max_cost is not None else conf["max_cost_per_call_usd"]
    warn = []
    if (rec["cost"] or 0) > limit:
        warn.append(f"costo ${rec['cost']:.4f} sopra la soglia ${limit:.2f}")
    if rec["finish"] == "length":
        warn.append("risposta troncata (max_tokens): rilancia con -t più alto o chiedi meno")

    if a.json:
        print(json.dumps({"text": text, **rec, "warnings": warn}, ensure_ascii=False, indent=2))
    else:
        print(text)
        meta = f"[or.py] {rec['model']} | in {rec['prompt_tokens']} / out {rec['completion_tokens']} tok | ${rec['cost'] or 0:.4f} | {rec['seconds']}s"
        print(meta + ("".join(" | ATTENZIONE: " + w for w in warn)), file=sys.stderr)


if __name__ == "__main__":
    main()
