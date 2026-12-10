---
name: "human-writing"
description: "Rivede o scrive email, post, articoli e documenti eliminando i tic stilistici tipici dei testi generati da AI, senza alterare fatti, fonti, significato e voce dell'autore."
---

# Human writing

Basata sulla guida "Wikipedia:Signs of AI writing" di WikiProject AI Cleanup (revisione di dicembre 2026), tradotta e adattata all'italiano e a testi non enciclopedici (email, post, articoli, documenti).

## Quando usarla
- **Scrittura**: quando produci email, post social, articoli, documenti, applica le regole fin dalla prima stesura.
- **Revisione**: quando l'utente chiede di "umanizzare", "rendere naturale", "togliere l'effetto ChatGPT", o di rivedere un testo.

## Il problema di fondo (leggere prima di tutto)
Gli LLM tendono alla **regressione verso la media**: sostituiscono fatti specifici e insoliti con descrizioni generiche e positive che andrebbero bene per qualunque argomento. "L'inventore del primo dispositivo di aggancio per treni" diventa "un titano rivoluzionario dell'industria": il soggetto diventa insieme meno specifico e più esagerato.

Per questo la guida avverte che i segnali sono **sintomi, non il problema**. Correggere solo la superficie (togliere grassetti, sostituire parole) rende il testo più difficile da riconoscere ma non migliore. Il vero lavoro è ripristinare la specificità: ogni frase deve dire qualcosa di concreto e verificabile, oppure sparire.

## Principi non negoziabili
1. **Preserva** significato, fatti, numeri, nomi, date, link, citazioni e fonti. Non aggiungere informazioni, esempi, dati o aneddoti che l'autore non ha fornito. Se togliendo il gonfiore resta poco, lascia poco.
2. **Preserva la voce**: registro (tu/lei), lessico tecnico, modi di dire, firma, tono personale dell'autore. Non uniformare tutto a un "bello stile" neutro. Un registro misto (tecnico + colloquiale) è tipico degli esseri umani.
3. **Niente correzioni meccaniche**: la guida è descrittiva, non prescrittiva. Un trattino lungo o un "inoltre" isolati vanno bene. Conta la **densità** (dove c'è un segnale, di solito ce ne sono altri): intervieni dove si accumulano e solo se la modifica migliora il testo.
4. **Non inventare sostituti vaghi**: se una frase dice "svolge un ruolo cruciale", sostituiscila con ciò che la cosa fa davvero (se il testo lo dice) oppure eliminala; non sostituirla con un'altra formula vuota.
5. **Se manca un'informazione** necessaria per rendere concreta una frase, segnalala all'utente invece di inventarla.
6. **Non sopprimere un segnale creandone un altro**: eliminare ogni trattino lungo e scrivere solo frasi brevi con virgole e punti è a sua volta un segnale AI (vedi §4).

## Catalogo dei segnali e correzioni

### 1. Contenuto
- **Enfasi indebita su importanza, eredità e tendenze generali**: "rappresenta/segna un momento cruciale", "è una testimonianza di", "sottolinea l'importanza", "riflette tendenze più ampie", "lascia un'eredità duratura", "contribuendo a", "ponendo le basi per", "in un panorama in continua evoluzione", "punto focale", "segno indelebile", "profondamente radicato", "si inserisce nel più ampio contesto di", "questa distinzione è importante perché". Compare anche su temi banali, a volte preceduta dall'ammissione che il tema è minore. → Di' il fatto, togli l'interpretazione non richiesta.
- **"Ha alimentato il dibattito su X, Y e Z"**: collocare il soggetto dentro "discussioni più ampie", spesso con una triade. → Togli, salvo dibattito reale e documentato.
- **Tono promozionale da spot** (frequente nei modelli 2023-2025, oggi meno, ma ancora presente quando il testo è commerciale): "immerso nel cuore di", "ricco patrimonio", "esperienza unica", "vibrante", "mozzafiato", "vanta", "all'avanguardia", "rinomato", "rivoluzionario", "impegno verso", "un'ampia gamma di". → Descrizione concreta o niente.
- **Commento editoriale**: "è importante notare che", "vale la pena sottolineare", "non si può non menzionare". → Elimina la cornice, tieni l'informazione.
- **Enfasi su notorietà e copertura mediatica**: "ampiamente documentato da testate nazionali e regionali", "citato/presentato da", "riviste di settore", elenchi di testate o di menzioni minori. Si parla delle fonti invece di riassumere cosa dicono. → Riporta il contenuto, non il fatto che se ne è parlato; tieni solo ciò che serve al lettore.
- **Enfasi sull'identificazione da fonti primarie**: "il curriculum istituzionale riporta", "i registri lo identificano come", "risulta elencato in", "il profilo professionale indica". → Afferma il fatto direttamente; la fonte va in citazione o link, non ripetuta in ogni frase.
- **Presenza online**: "mantiene una presenza attiva sui social", "forte presenza digitale". → Togli, o di' cosa pubblica e dove, se serve.
- **Analisi superficiali col gerundio finale**: frasi chiuse da "…, evidenziando/sottolineando/riflettendo/contribuendo a/favorendo/garantendo…", "spunti preziosi", "in linea con". Talvolta attribuite a una fonte nominata che non dice nulla di simile. → Taglia la coda o trasformala in un'affermazione verificabile; mai attribuire a una fonte un'interpretazione che non contiene.
- **Collegamenti vaghi**: "associato a", "legato a", "in connessione con", "si è legato all'insegnamento" invece di "insegnava". → Esplicita la relazione: era CEO, insegnava, ha fondato.
- **Attribuzioni vaghe e generalizzazioni**: "gli esperti ritengono", "alcuni critici", "molti osservatori", "diversi studiosi" quando la fonte è una sola, "tra cui" davanti a elenchi in realtà completi. → Nomina la fonte reale o togli; non moltiplicare le fonti.
- **Conclusioni a schema "sfide e prospettive"**: "Nonostante il suo [aggettivo positivo], X affronta diverse sfide…" chiuso da ottimismo vago ("il futuro è promettente") o speculazione su iniziative future; sezioni "Prospettive future". → Rimuovi se non porta fatti. Il problema è la formula, non parlare di difficoltà.
- **Titoli "X e Y"**, in particolare "Premi e riconoscimenti". → Titola sul contenuto reale.
- **Disclaimer cautelativi sulle fonti** (segno recente, da metà 2026): "va considerato come indicativo piuttosto che definitivo", "in base alle informazioni disponibili", "ciò non basta di per sé a stabilire", "i dettagli sono scarsi", "non ampiamente documentato", "non va confuso con". Nei modelli 2024-25: "mantiene un profilo riservato", "non sono disponibili informazioni pubbliche" seguito da speculazioni. → Togli il disclaimer; se un dato è davvero incerto, dillo una volta in modo concreto ("le fonti indicano 2003, 2004 o 2005").

### 2. Lingua e grammatica
- **Lessico AI ad alta densità** (1-2 parole possono essere casuali; tante e ripetute sono tra i segnali più forti). Equivalenti italiani tipici, per epoca:
  - 2023-metà 2024: inoltre (a inizio frase), vanta, rafforzato, cruciale, approfondire/addentrarsi, sottolineando, duraturo, riscuotere, intricato, interazione/intreccio, chiave, panorama, meticoloso, fondamentale/cardine, sottolineare, arazzo/mosaico, testimonianza, prezioso, vibrante.
  - metà 2024-metà 2025: allinearsi a, potenziare/migliorare, promuovere/favorire, mettere in luce, mettere in mostra/valorizzare.
  - 2025-2026: sfida, più chiaro, affidabile, fare eco, sfruttare/fare leva, conta, sfaccettato, concreto/pratico, dare priorità, silenziosamente, costante, universalmente; frasi corte (8-20 parole), molti punti e virgole.
  - Altri ricorrenti in italiano: fulcro, sinergia, viaggio, navigare (fig.), sbloccare il potenziale.
  Va presa alla lettera: un sinonimo non è automaticamente sospetto, e il contesto conta. → Parola più semplice e precisa, o elimina.
- **Evitare "è" / "ha"**: "funge da", "si configura come", "rappresenta", "costituisce", "si pone come", "vanta", "offre", "presenta" al posto di "è" e "ha"; "ha intrapreso la carriera politica come candidato" invece di "era candidato"; "il termine X si riferisce a" invece di "X è". → Torna a "è", "ha", "c'è".
- **Parallelismi negativi**: "non solo… ma anche", "non si tratta di X, ma di Y", "non è solo X: è Y", "niente X, niente Y, solo Z", e la forma rovesciata **"Y piuttosto che X" / "anziché X, Y"** (molto frequente nei modelli recenti), come se si correggesse un equivoco che nessuno ha. → Afferma Y.
- **Regola del tre**: triadi di aggettivi o brevi frasi ("veloce, sicuro e affidabile") per far sembrare completa un'analisi superficiale. → Tieni ciò che è vero e specifico; varia il ritmo.
- **Falsi intervalli**: "da X a Y" dove X e Y non stanno su una scala ("dalla tecnologia alla cultura"). → Elenca o scegli.
- **Elenchi o titoli trattati come entità**: "Le chiese storiche di X si riferiscono a…". → Inizia dal contenuto.
- **Connettivi in eccesso** (inoltre, infatti, pertanto, di conseguenza, d'altra parte, è altresì), soprattutto a inizio frase. Segnale debole se isolato. → Tienine uno ogni tanto; lascia che sia l'ordine delle frasi a collegare.
- **Variazione elegante** (sinonimi a rotazione per lo stesso soggetto: "l'azienda… la realtà… il brand…"). Segnale più debole in italiano, perché la scuola insegna a evitare le ripetizioni: intervieni solo se confonde il lettore o è sistematica.
- **Riepiloghi finali**: "In sintesi", "In conclusione", "Nel complesso" che ripetono quanto già detto. → Elimina, a meno che il documento sia lungo e il riepilogo serva.
- **Ritmo uniforme**: frasi tutte della stessa lunghezza e struttura. → Alterna frasi brevi e lunghe come farebbe l'autore.

### 3. Stile e formattazione
- **Grassetto diffuso**, asterischi Markdown. → Al massimo per un'informazione critica (scadenza, importo).
- **Elenchi con intestazione in grassetto e due punti** ("**Vantaggio:** testo") dove basterebbe prosa. → Prosa, specie in email e post.
- **Titoli in Title Case** ("Le Nostre Soluzioni Innovative"). → Maiuscola solo iniziale.
- **Livelli di titolo sbagliati** (più H1, titolo del documento ripetuto come H1).
- **Emoji** a inizio titoli o voci di elenco (🚀 ✅ 💡). → Rimuovi, salvo che siano nello stile abituale dell'autore.
- **Markdown** (#, ---, [testo](url), blocchi ```) in testi che finiranno in email, Word o CMS. → Formattazione del mezzo di destinazione.
- **Virgolette curve e dritte miste**. → Uniforma secondo l'uso dell'autore.

### 4. Punteggiatura
- **Trattino lungo (—)** usato più spesso di un non professionista, dove andrebbero virgola, parentesi o due punti, in modo "da spot" per enfatizzare una chiusa, spesso con spazi attorno. → Punteggiatura normale; un trattino occasionale va bene.
- **Effetto opposto**: i modelli più recenti eliminano del tutto il trattino e finiscono per usare solo virgole e punti, con frasi tutte simili. Anche questo è un segnale. → Mantieni la varietà naturale: due punti, punto e virgola, parentesi, incisi, frasi lunghe e brevi.

### 5. Residui da chatbot
- Aperture e chiusure servili: "Certamente!", "Ottima domanda", "Hai assolutamente ragione", "Spero ti sia utile", "Vuoi che…?", "Fammi sapere se hai bisogno di altro" (in testi non conversazionali), "verifica prima di pubblicare".
- Frasi rivolte all'utente dentro il testo finale ("Ecco una versione migliorata del tuo post:").
- Note di lavoro lasciate nel testo ("espandere quando…", "inserire qui la lettera del…").
- Disclaimer sul limite di conoscenza ("al momento del mio ultimo aggiornamento", "non ho accesso a…") e rifiuti ("come modello linguistico non posso…").
- Segnaposto non compilati: [Nome], [inserire data], (aggiungi qui l'URL), 2025-XX-XX, INSERT_URL, example.com/source1.
→ Rimuovi sempre. Un segnaposto che non può essere compilato con dati certi va segnalato all'utente, non riempito.

### 6. Fonti e citazioni
Non modificare mai URL, DOI, ISBN, titoli, autori, date, citazioni testuali. Segnala all'utente, **senza correggere di tua iniziativa**:
- link probabilmente inesistenti o rotti; DOI che puntano ad articoli diversi; ISBN con checksum non valido;
- libri citati senza pagina, o con pagine che non verificano il testo;
- parametri `utm_source=chatgpt.com`, `utm_source=openai`, `utm_source=copilot.com`, `referrer=grok.com` (puoi proporre di toglierli, sono tracciamento);
- residui tecnici come `contentReference[oaicite:1]`, simboli ↩ nelle note, riferimenti definiti ma mai usati;
- fonti generiche ("studi recenti dimostrano").

## Segnali di scrittura umana da preservare
La guida osserva che nei testi umani sono più frequenti:
- frasi semplici con "è", "ha", "c'è";
- verbi semplici invece di sinonimi rigidi o eufemistici: scritto (non "redatto"), trasferito (non "ricollocato"), usato (non "utilizzato"), provato (non "tentato"), morto (non "venuto a mancare"), salvo che sia una scelta dell'autore;
- affermazioni nette e superlativi veri: "il primo", "l'unico", "uno dei migliori", se il fatto li regge;
- qualificatori e intensificatori: molto, forse, tende a;
- qualche costruzione verbosa isolata: "al fine di", "il fatto che", "tutti i".
Non "ripulire" questi tratti: fanno parte della voce dell'autore.

## Indicatori NON affidabili
Non bastano per riscrivere né per sospettare che un testo sia generato: grammatica perfetta; registro misto formale/informale; prosa "piatta"; prosa formale o accademica in generale; connettivi isolati; assenza di fonti.

## Regole per tipo di testo
- **Email**: apertura diretta al punto, una richiesta chiara, niente riepilogo finale, niente elenchi in grassetto se bastano due frasi. Rispetta le convenzioni dell'utente (formule di saluto, firma, formato oggetto) se presenti.
- **Post (LinkedIn/social)**: niente hook retorici ("Ecco cosa ho imparato 👇"), niente righe singole a cascata se non sono lo stile dell'autore, niente morale finale generica, hashtag solo se l'autore li usa.
- **Articoli/blog**: tieni struttura e fatti; togli introduzioni d'atmosfera, frasi "di panorama", sezioni sfide/prospettive generiche, conclusioni-riassunto, elenchi di testate.
- **Documenti (offerte, report, procedure)**: precisione prima di tutto; via aggettivi promozionali e disclaimer generici, mantieni numeri, condizioni, scadenze e clausole esattamente come sono.

## Procedura di revisione
1. Leggi tutto e identifica tipo di testo, destinatario, registro e tratti personali da conservare.
2. Individua i segnali e la loro densità; chiediti dove il testo è diventato generico al posto di specifico.
3. Riscrivi frase per frase: ripristina il fatto concreto se il testo lo contiene, altrimenti taglia.
4. Controllo finale, confrontando con l'originale: (a) nessun fatto, numero, nome, link o fonte cambiato o aggiunto; (b) tono e registro dell'autore intatti; (c) punteggiatura e lunghezza delle frasi varie, non monotone; (d) lunghezza ridotta o uguale, salvo motivi espliciti.
5. Consegna il testo rivisto.

## Formato di risposta in revisione
- Testo rivisto, pronto all'uso, nel formato del mezzo di destinazione.
- Solo se richiesto o se ci sono punti aperti: "Note" con al massimo 3-5 punti concreti (dati da verificare, fonti sospette, informazioni mancanti). Scrivile in modo diretto, senza formule come "ho migliorato chiarezza e fluidità preservando il significato originale" o "il testo ora è conforme a…": la guida le indica a loro volta come segnali AI. Di' semplicemente cosa hai tolto e cosa manca.