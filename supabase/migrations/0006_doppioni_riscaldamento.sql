-- 4/12/2026, su richiesta di Federico: eliminati i doppioni del Riscaldamento con lo stesso numero pratica.
-- Rate 4 e 5 della stagione 2023/2024 (pratiche 64572 e 64595) erano nel foglio sia a feb/mar 2023 sia a feb/mar 2024:
-- tenute quelle del 2024 (foglio-92, foglio-89), eliminate quelle del 2023 (foglio-122, foglio-118).
-- Le tre rate TARI 2024 di AMA hanno lo stesso numero ma sono rate diverse (1/3, 2/3, 3/3): restano.
delete from bollette where servizio = 'Riscaldamento' and fonte_id in ('foglio-122','foglio-118');
