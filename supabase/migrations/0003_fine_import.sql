-- 4/12/2026: le 212 righe del foglio sono state caricate direttamente sull'utente di Federico
-- (il primo passaggio automatico era andato perso quando l'utente è stato ricreato).
-- Tolti trigger, funzione e tabella d'attesa dell'import: non servono più.
drop trigger if exists assegna_import on auth.users;
drop function if exists public.assegna_import();
drop table if exists public.import_foglio;
drop extension if exists http;
