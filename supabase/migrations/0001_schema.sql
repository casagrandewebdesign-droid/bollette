-- Bollette — schema su Supabase (progetto "bollette", separato da "finanze").
-- Prende il posto della tab "Generale" del foglio Google "Bollette" e del motore Apps Script.
-- Un solo utente (Federico): ogni riga ha user_id e la RLS lascia vedere/modificare solo le proprie.
create extension if not exists pgcrypto;

create table bollette (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null default auth.uid() references auth.users on delete cascade,
  servizio   text not null,                 -- vecchia colonna "Cluster": Luce, GAS, Condominio…
  fonte      text not null default '',      -- fornitore
  numero     text not null default '',      -- numero pratica / fattura
  scadenza   date,
  causale    text not null default '',
  importo    numeric(12,2) not null default 0,   -- negativo = rimborso
  pagata     date,
  modalita   text not null default '',
  dettagli   text not null default '',      -- consumo, es. "320 kWh" o "25 smc"
  anno       int not null,                  -- anno di competenza
  fonte_id   text,                          -- import dal foglio: 'foglio-<riga>'
  creato     timestamptz not null default now(),
  modificato timestamptz not null default now(),
  unique (user_id, fonte_id)
);
create index bollette_anno_idx on bollette (user_id, anno);

alter table bollette enable row level security;
create policy "solo le mie righe" on bollette for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create function tocca_modificato() returns trigger language plpgsql set search_path = '' as $$
begin new.modificato := now(); return new; end $$;
create trigger bollette_modificato before update on bollette
  for each row execute function tocca_modificato();
