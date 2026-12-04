-- Bollette ricorrenti (es. Iliad ogni mese il 23): l'app chiama genera_ricorrenti() a ogni apertura
-- e la funzione crea le bollette dovute, una per scadenza, senza doppioni.
create table ricorrenti (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  servizio    text not null,
  fonte       text not null default '',
  causale     text not null default '',
  importo     numeric(12,2) not null,
  modalita    text not null default '',
  ogni_mesi   int not null default 1 check (ogni_mesi between 1 and 12),
  giorno      int not null check (giorno between 1 and 31),   -- 31 = ultimo giorno del mese
  prossima    date not null,                -- prossima scadenza ancora da creare
  addebito    boolean not null default true, -- true: alla scadenza la bolletta risulta pagata da sola
  anticipo    int not null default 7,       -- giorni prima della scadenza in cui compare (da pagare)
  attiva      boolean not null default true,
  creato      timestamptz not null default now()
);
alter table ricorrenti enable row level security;
create policy "solo le mie righe" on ricorrenti for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- Crea le bollette delle ricorrenti dell'utente fino a oggi + anticipo, e segna pagate
-- quelle in addebito la cui scadenza è passata. Restituisce quante bollette ha creato.
create function public.genera_ricorrenti() returns int language plpgsql security invoker set search_path = '' as $$
declare r public.ricorrenti; d date; n int := 0; oggi date := (now() at time zone 'Europe/Rome')::date;
begin
  for r in select * from public.ricorrenti where user_id = auth.uid() and attiva for update loop
    d := r.prossima;
    while d <= oggi + r.anticipo loop
      insert into public.bollette (servizio,fonte,causale,importo,scadenza,pagata,modalita,anno,fonte_id)
      values (r.servizio, r.fonte, r.causale, r.importo, d, case when r.addebito and d <= oggi then d end,
              r.modalita, extract(year from d)::int, 'ric-'||r.id||'-'||d)
      on conflict (user_id, fonte_id) do nothing;
      if found then n := n + 1; end if;
      -- scadenza successiva: + ogni_mesi, col giorno scelto (o l'ultimo del mese se più corto)
      d := (date_trunc('month', d) + make_interval(months => r.ogni_mesi))::date;
      d := least(d + (r.giorno - 1), (date_trunc('month', d) + interval '1 month - 1 day')::date);
    end loop;
    update public.ricorrenti set prossima = d where id = r.id and prossima <> d;
  end loop;
  -- addebiti arrivati a scadenza: pagati in automatico
  update public.bollette b set pagata = b.scadenza
    from public.ricorrenti rr
   where b.user_id = auth.uid() and b.pagata is null and b.scadenza <= oggi
     and rr.addebito and b.fonte_id like 'ric-'||rr.id||'-%';
  return n;
end $$;
revoke execute on function public.genera_ricorrenti() from public, anon;
grant execute on function public.genera_ricorrenti() to authenticated;
