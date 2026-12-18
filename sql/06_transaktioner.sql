-- MortgageFlow – Testa transaktionshantering
-- Tre verksamhetsscenarier. Kör varje scenario steg för steg:
--   1. Kontroll FÖRE  2. Transaktionen  3. Kontroll EFTER
-- Transaktion 1 och 3 slutar med COMMIT och ändrar alltså testdatan.
-- Återställ därefter med 03_aterstall_testdata.sql och 02_testdata.sql.

SET search_path = mortgageflow;

-- =====================================================================
-- TRANSAKTION 1 – Lyckad transaktion med BEGIN och COMMIT
-- Scenario: Handläggare Anna (anställd 1) godkänner ansökan 10 efter
--           kreditkontrollen. Tre tabeller ändras: application, decision
--           och application_history. Antingen sparas alla tre ändringar,
--           eller ingen.
-- =====================================================================

-- T1 FÖRE: status Kreditkontroll pågår, inget beslut, 3 historikrader
SELECT a.application_id, a.status,
       (SELECT COUNT(*) FROM decision d WHERE d.application_id = a.application_id)            AS antal_beslut,
       (SELECT COUNT(*) FROM application_history h WHERE h.application_id = a.application_id) AS antal_historik
FROM application AS a
WHERE a.application_id = 10;

-- T1 TRANSAKTIONEN
BEGIN;

UPDATE application
SET status = 'Godkänd'
WHERE application_id = 10;

INSERT INTO decision (decision_id, application_id, decision, case_officer_id)
VALUES (13, 10, 'Godkänd', 1);

INSERT INTO application_history (application_id, old_status, new_status, changed_by_id)
VALUES (10, 'Kreditkontroll pågår', 'Godkänd', 1);

COMMIT;

-- T1 EFTER: status Godkänd, 1 beslut, 4 historikrader
SELECT a.application_id, a.status,
       (SELECT COUNT(*) FROM decision d WHERE d.application_id = a.application_id)            AS antal_beslut,
       (SELECT COUNT(*) FROM application_history h WHERE h.application_id = a.application_id) AS antal_historik
FROM application AS a
WHERE a.application_id = 10;


-- =====================================================================
-- TRANSAKTION 2 – Fel uppstår och ROLLBACK används
-- Scenario: Handläggare Johan (anställd 2) avslår ansökan 11, men glömmer
--           att ange en orsak. Statusändringen och historikraden lyckas,
--           men beslutet avvisas av decision_check. Hela transaktionen
--           rullas tillbaka, så att ansökan inte står som Avslagen utan beslut.
-- =====================================================================

-- T2 FÖRE: status Kreditkontroll pågår, inget beslut, 3 historikrader
SELECT a.application_id, a.status,
       (SELECT COUNT(*) FROM decision d WHERE d.application_id = a.application_id)            AS antal_beslut,
       (SELECT COUNT(*) FROM application_history h WHERE h.application_id = a.application_id) AS antal_historik
FROM application AS a
WHERE a.application_id = 11;

-- T2 TRANSAKTIONEN
BEGIN;

UPDATE application
SET status = 'Avslagen'
WHERE application_id = 11;

INSERT INTO application_history (application_id, old_status, new_status, changed_by_id)
VALUES (11, 'Kreditkontroll pågår', 'Avslagen', 2);

-- Fel: avslag utan orsak (reason saknas) → decision_check
INSERT INTO decision (decision_id, application_id, decision, case_officer_id)
VALUES (14, 11, 'Avslagen', 2);

ROLLBACK;

-- T2 EFTER: samma som FÖRE – status Kreditkontroll pågår, inget beslut, 3 historikrader
SELECT a.application_id, a.status,
       (SELECT COUNT(*) FROM decision d WHERE d.application_id = a.application_id)            AS antal_beslut,
       (SELECT COUNT(*) FROM application_history h WHERE h.application_id = a.application_id) AS antal_historik
FROM application AS a
WHERE a.application_id = 11;


-- =====================================================================
-- TRANSAKTION 3 – SAVEPOINT och ROLLBACK TO SAVEPOINT
-- Scenario: Kunden Amanda (kund 20) skickar in komplettering för ansökan 13.
--           Handläggaren registrerar en lönespecifikation och sätter en
--           SAVEPOINT. Nästa fil är för stor (12 MB) och avvisas. Med
--           ROLLBACK TO SAVEPOINT ångras bara den delen. Lönespecifikationen
--           behålls, ansökan går vidare till kreditkontroll och allt sparas.
-- =====================================================================

-- T3 FÖRE: status Komplettering krävs, 1 dokument, 3 historikrader
SELECT a.application_id, a.status,
       (SELECT COUNT(*) FROM document d WHERE d.application_id = a.application_id)            AS antal_dokument,
       (SELECT COUNT(*) FROM application_history h WHERE h.application_id = a.application_id) AS antal_historik
FROM application AS a
WHERE a.application_id = 13;

-- T3 TRANSAKTIONEN
BEGIN;

INSERT INTO document (document_id, application_id, document_type, file_name,
                      file_format, file_size_bytes, virus_scan_status, uploaded_by_customer_id)
VALUES (9, 13, 'Lönespecifikation', 'lonespec_nov_app13.pdf', 'PDF', 819200, 'Ren', 20);

SAVEPOINT efter_lonespec;

-- Fel: filen är 12 MB → document_file_size_bytes_check
INSERT INTO document (document_id, application_id, document_type, file_name,
                      file_format, file_size_bytes, uploaded_by_customer_id)
VALUES (10, 13, 'Anställningsintyg', 'intyg_app13.pdf', 'PDF', 12582912, 20);

ROLLBACK TO SAVEPOINT efter_lonespec;

UPDATE application
SET status = 'Kreditkontroll pågår'
WHERE application_id = 13;

INSERT INTO application_history (application_id, old_status, new_status, changed_by_id)
VALUES (13, 'Komplettering krävs', 'Kreditkontroll pågår', 7);

COMMIT;

-- T3 EFTER: status Kreditkontroll pågår, 2 dokument (den stora filen finns inte), 4 historikrader
SELECT a.application_id, a.status,
       (SELECT COUNT(*) FROM document d WHERE d.application_id = a.application_id)            AS antal_dokument,
       (SELECT COUNT(*) FROM application_history h WHERE h.application_id = a.application_id) AS antal_historik
FROM application AS a
WHERE a.application_id = 13;

SELECT document_id, document_type, file_name, file_size_bytes
FROM document
WHERE application_id = 13
ORDER BY document_id;

