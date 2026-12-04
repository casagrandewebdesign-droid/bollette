-- 4/12/2026, su richiesta di Federico: per il Riscaldamento l'anno di competenza è l'anno della scadenza
-- (prima era l'anno della stagione, es. rata di gennaio 2026 contata nel 2025). 17 bollette cambiate.
update bollette set anno = extract(year from scadenza)::int
 where servizio = 'Riscaldamento' and scadenza is not null and anno <> extract(year from scadenza)::int;
