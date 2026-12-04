# Bollette — mappa per Claude

App personale di Federico: PWA su GitHub Pages + database Supabase (progetto **"bollette"**, separato da "finanze"). Il vecchio motore Apps Script e il foglio Google "Bollette" sono dismessi dal 4/12/2026 (il foglio resta come archivio).
Rispondi in italiano. Le istruzioni manuali vanno date in chat, pronte da copiare.

| Cosa | Dove |
|---|---|
| App (HTML+CSS+JS in un file) | `index.html` — sezioni: Stato & config · API (Supabase) · Caricamento · Render · Form · Scansione · Navigazione · Accesso |
| Collegamento a Supabase | `config.js` (URL + chiave publishable, pubblici) |
| Service worker | `sw.js` (cache `bollette-vN`: alzare N quando cambiano i file) |
| Database | `supabase/migrations/*.sql` (già applicate, in ordine; nuove col connettore Supabase `apply_migration`) |

- Progetto Supabase "bollette": id `fssynkckpadjhlbizazd` (Francoforte), https://fssynkckpadjhlbizazd.supabase.co. Un solo utente, RLS "solo le mie righe".
- Tabella `bollette`: servizio (Luce, GAS, Condominio…), fonte (fornitore), numero, scadenza, causale, importo, pagata, modalita, dettagli (consumo "320 kWh"/"25 smc"), anno (competenza). Import dal foglio: `fonte_id` = `foglio-<riga>`.
- `import_foglio` + trigger `assegna_import` su auth.users: le righe del foglio passano al primo utente creato, poi la tabella resta vuota (si può eliminare).
- L'app usa le stesse azioni del vecchio motore (`api('bollette'|'addBolletta'|'updateBolletta'|'deleteBolletta')`); `row` = id della bolletta.
- Scansione bollette: chiamata diretta dal browser a Gemini o Claude con la chiave salvata sul dispositivo.
- Repo gemello: `casagrandewebdesign-droid/finanze`.
