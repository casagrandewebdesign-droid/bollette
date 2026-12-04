# Bollette — mappa per Claude

App personale di Federico: PWA su GitHub Pages + database Supabase (progetto **"bollette"**, separato da "finanze"). Il vecchio motore Apps Script e il foglio Google "Bollette" sono dismessi dal 4/12/2026 (il foglio resta come archivio).
Rispondi in italiano. Le istruzioni manuali vanno date in chat, pronte da copiare.

| Cosa | Dove |
|---|---|
| App (HTML+CSS+JS in un file) | `index.html` — sezioni: Stato & config · API (Supabase) · Caricamento · Render · Form · Scansione · Navigazione · Accesso |
| Collegamento a Supabase | `config.js` (URL + chiave publishable, pubblici) |
| Service worker | `sw.js` (cache `bollette-vN`: alzare N quando cambiano i file; senza cache HTTP e con ricarica automatica della pagina) |
| Database | `supabase/migrations/*.sql` (già applicate, in ordine; nuove col connettore Supabase `apply_migration`) |

- Progetto Supabase "bollette": id `fssynkckpadjhlbizazd` (Francoforte), https://fssynkckpadjhlbizazd.supabase.co. Un solo utente, RLS "solo le mie righe".
- Tabella `bollette`: servizio (Luce, GAS, Condominio…), fonte (fornitore), numero, scadenza, causale, importo, pagata, modalita, dettagli (consumo "320 kWh"/"25 smc"), anno (competenza). Import dal foglio: `fonte_id` = `foglio-<riga>`.
- Import del foglio fatto il 4/12/2026 (212 righe); trigger e tabella d'attesa rimossi (`0003_fine_import.sql`).
- Più utenti possibili: ognuno vede solo le sue bollette (RLS su `user_id`); un utente nuovo parte vuoto. Cancellare un utente cancella anche le sue bollette.
- Tabella `ricorrenti` (es. Iliad ogni mese il 23): `prossima` = prossima scadenza da creare, `giorno` (31 = fine mese), `ogni_mesi`, `addebito` (pagata da sola alla scadenza), `anticipo` (giorni prima in cui compare). L'app chiama `rpc('genera_ricorrenti')` a ogni caricamento: crea le bollette dovute con `fonte_id` = `ric-<id>-<data>` (niente doppioni) e segna pagate quelle in addebito scadute. Gestione in Impostazioni o dal dettaglio di una bolletta ("Rendi ricorrente").
- Grafici consumi: in Storico colonne per anno (Luce kWh, Gas smc, `barChart`), tocco → scheda andamento tab "Consumi" (colonne bolletta per bolletta + tabella per anno; anno in corso con *).
- Prezzo unitario (andamento di Luce/GAS, tab €/kWh o €/smc): importo ÷ consumo del campo `dettagli` ("320 kWh", "25 smc"; "kWt" vale come kWh); medie pesate.
- L'app usa le stesse azioni del vecchio motore (`api('bollette'|'addBolletta'|'updateBolletta'|'deleteBolletta')`); `row` = id della bolletta.
- Scansione bollette: chiamata diretta dal browser a Gemini o Claude con la chiave salvata sul dispositivo. Gemini: lista `AI_MODEL.gemini` (se un modello è sovraccarico, 429, 404 o va in timeout di 60 s passa al successivo); niente `temperature` (rifiutata dai Gemini 3.6+). Avviso doppioni sul numero pratica (confronto senza spazi/simboli/zeri iniziali, secondo tocco su Salva per confermare).
- Repo gemello: `casagrandewebdesign-droid/finanze`.
