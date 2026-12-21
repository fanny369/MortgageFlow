-- MortgageFlow – Del 4.2: Testa dataintegritet
-- 14 testfall: ett negativt och ett positivt för vart och ett av de sju testområdena.
-- Kör ETT testfall i taget. Positiva testfall körs i en transaktion:
-- kör först fram till SELECT och se resultatet, kör sedan ROLLBACK separat.

SET search_path = mortgageflow;

-- =====================================================================
-- Testfall-ID:        TC-01
-- Titel:              Dubblett av kund-ID
-- Syfte:              Negativ test av primärnycklar: dubblett av kund-ID ska avvisas.
-- Krav:               KRAV-01 (se docs/krav.md)
-- Förvillkor:         Kund 1 finns
-- Testdata:           Ny kund med customer_id = 1
-- Teststeg:
--   1. Kontrollera att kund 1 finns: SELECT customer_id FROM customer WHERE customer_id = 1; (1 rad)
--   2. Lägg in en ny kund med customer_id = 1.
--   3. Läs felmeddelandet under Messages och kontrollera att villkoret är customer_pkey.
--   4. Kontrollera att antalet kunder inte har ändrats: SELECT COUNT(*) FROM customer; (26)
-- Förväntat resultat: Databasen avvisar raden eftersom kund-ID 1 redan finns (customer_pkey)
-- Prioritet:          Hög
-- =====================================================================
INSERT INTO customer (customer_id, personnummer, first_name, last_name, email,
                      address, postal_code, city, civil_status)
VALUES (1, '19920101-2393', 'Test', 'Testsson', 'tc01@example.test',
        'Testvägen 1', '123 45', 'Stockholm', 'Ogift');

-- =====================================================================
-- Testfall-ID:        TC-02
-- Titel:              Ny kund med nytt ID
-- Syfte:              Positiv test av primärnycklar: ny kund med nytt ID ska accepteras.
-- Krav:               KRAV-01, KRAV-02 (se docs/krav.md)
-- Förvillkor:         Kund 27 finns inte
-- Testdata:           Ny kund med customer_id = 27, utan status och datum
-- Teststeg:
--   1. Kontrollera att kund 27 inte finns: SELECT customer_id FROM customer WHERE customer_id = 27; (0 rader)
--   2. Kör BEGIN; och lägg in kund 27 utan status och datum.
--   3. Kör SELECT customer_id, status, created_date FROM customer WHERE customer_id = 27; och kontrollera att status är Aktiv och datumet är dagens.
--   4. Kör ROLLBACK;.
-- Förväntat resultat: Raden sparas. Status blir Aktiv och created_date dagens datum (DEFAULT)
-- Prioritet:          Medel
-- =====================================================================
BEGIN;
INSERT INTO customer (customer_id, personnummer, first_name, last_name, email,
                      address, postal_code, city, civil_status)
VALUES (27, '19920101-2393', 'Test', 'Testsson', 'tc02@example.test',
        'Testvägen 1', '123 45', 'Stockholm', 'Ogift');
SELECT customer_id, status, created_date FROM customer WHERE customer_id = 27;
ROLLBACK;

-- =====================================================================
-- Testfall-ID:        TC-03
-- Titel:              Ansökan för en bostad som inte finns
-- Syfte:              Negativ test av främmande nycklar: ansökan för en bostad som inte finns ska avvisas.
-- Krav:               KRAV-03 (se docs/krav.md)
-- Förvillkor:         Bostad 999 finns inte
-- Testdata:           Ny ansökan med property_id = 999
-- Teststeg:
--   1. Kontrollera att bostad 999 inte finns: SELECT property_id FROM property WHERE property_id = 999; (0 rader)
--   2. Lägg in ansökan 23 med property_id = 999.
--   3. Läs felmeddelandet under Messages och kontrollera att villkoret är application_property_id_fkey.
--   4. Kontrollera att ansökan 23 inte finns: SELECT application_id FROM application WHERE application_id = 23; (0 rader)
-- Förväntat resultat: Databasen avvisar raden: application_property_id_fkey
-- Prioritet:          Hög
-- =====================================================================
INSERT INTO application (application_id, property_id, loan_amount)
VALUES (23, 999, 2000000);

-- =====================================================================
-- Testfall-ID:        TC-04
-- Titel:              Ansökan för en befintlig bostad
-- Syfte:              Positiv test av främmande nycklar: ansökan för en befintlig bostad ska accepteras.
-- Krav:               KRAV-03, KRAV-04 (se docs/krav.md)
-- Förvillkor:         Bostad 16 finns
-- Testdata:           Ny ansökan för bostad 16, lånebelopp 1 kr (gränsvärde), utan status
-- Teststeg:
--   1. Kontrollera att bostad 16 finns: SELECT property_id FROM property WHERE property_id = 16; (1 rad)
--   2. Kör BEGIN; och lägg in ansökan 23 för bostad 16 med lånebelopp 1 kr, utan status.
--   3. Kör SELECT application_id, property_id, loan_amount, status FROM application WHERE application_id = 23; och kontrollera att status är Ny.
--   4. Kör ROLLBACK;.
-- Förväntat resultat: Raden sparas med status Ny (DEFAULT)
-- Prioritet:          Medel
-- =====================================================================
BEGIN;
INSERT INTO application (application_id, property_id, loan_amount)
VALUES (23, 16, 1);
SELECT application_id, property_id, loan_amount, status FROM application WHERE application_id = 23;
ROLLBACK;

-- =====================================================================
-- Testfall-ID:        TC-05
-- Titel:              Kund utan e-post
-- Syfte:              Negativ test av obligatoriska fält: kund utan e-post ska avvisas.
-- Krav:               KRAV-05 (se docs/krav.md)
-- Förvillkor:         Kund 27 finns inte
-- Testdata:           Ny kund utan email
-- Teststeg:
--   1. Kontrollera att kund 27 inte finns: SELECT customer_id FROM customer WHERE customer_id = 27; (0 rader)
--   2. Lägg in kund 27 utan e-postadress.
--   3. Läs felmeddelandet under Messages och kontrollera att det gäller NOT NULL i kolumnen email.
--   4. Kontrollera att kund 27 fortfarande inte finns (samma SELECT som i steg 1).
-- Förväntat resultat: Databasen avvisar raden: NOT NULL i email
-- Prioritet:          Hög
-- =====================================================================
INSERT INTO customer (customer_id, personnummer, first_name, last_name,
                      address, postal_code, city, civil_status)
VALUES (27, '19920101-2393', 'Test', 'Testsson',
        'Testvägen 1', '123 45', 'Stockholm', 'Ogift');

-- =====================================================================
-- Testfall-ID:        TC-06
-- Titel:              Kund utan telefonnummer
-- Syfte:              Positiv test av obligatoriska fält: kund utan telefonnummer ska accepteras.
-- Krav:               KRAV-06 (se docs/krav.md)
-- Förvillkor:         Kund 27 finns inte
-- Testdata:           Ny kund med phone = NULL
-- Teststeg:
--   1. Kontrollera att kund 27 inte finns: SELECT customer_id FROM customer WHERE customer_id = 27; (0 rader)
--   2. Kör BEGIN; och lägg in kund 27 med phone = NULL.
--   3. Kör SELECT customer_id, phone FROM customer WHERE customer_id = 27; och kontrollera att raden finns och att phone är tomt.
--   4. Kör ROLLBACK;.
-- Förväntat resultat: Raden sparas
-- Prioritet:          Låg
-- =====================================================================
BEGIN;
INSERT INTO customer (customer_id, personnummer, first_name, last_name, email, phone,
                      address, postal_code, city, civil_status)
VALUES (27, '19920101-2393', 'Test', 'Testsson', 'tc06@example.test', NULL,
        'Testvägen 1', '123 45', 'Stockholm', 'Ogift');
SELECT customer_id, phone FROM customer WHERE customer_id = 27;
ROLLBACK;

-- =====================================================================
-- Testfall-ID:        TC-07
-- Titel:              En andra huvudsökande på samma ansökan
-- Syfte:              Negativ test av unika värden: en andra huvudsökande på samma ansökan ska avvisas.
-- Krav:               KRAV-07 (se docs/krav.md)
-- Förvillkor:         Ansökan 1 har huvudsökande kund 1
-- Testdata:           Kund 3 läggs till som huvudsökande på ansökan 1
-- Teststeg:
--   1. Kontrollera sökandena på ansökan 1: SELECT customer_id, applicant_role FROM application_applicant WHERE application_id = 1; (kund 1 är huvudsökande)
--   2. Lägg in kund 3 som huvudsökande på ansökan 1.
--   3. Läs felmeddelandet under Messages och kontrollera att villkoret är one_main_applicant.
--   4. Kör samma SELECT som i steg 1 och kontrollera att ingenting har ändrats.
-- Förväntat resultat: Databasen avvisar raden: one_main_applicant
-- Prioritet:          Hög
-- =====================================================================
INSERT INTO application_applicant (application_id, customer_id, applicant_role)
VALUES (1, 3, 'Huvudsökande');

-- =====================================================================
-- Testfall-ID:        TC-08
-- Titel:              En andra medsökande på samma ansökan
-- Syfte:              Positiv test av unika värden: en andra medsökande på samma ansökan ska accepteras.
-- Krav:               KRAV-08 (se docs/krav.md)
-- Förvillkor:         Ansökan 1 har huvudsökande kund 1 och medsökande kund 2
-- Testdata:           Kund 3 läggs till som medsökande på ansökan 1
-- Teststeg:
--   1. Kontrollera sökandena på ansökan 1: SELECT customer_id, applicant_role FROM application_applicant WHERE application_id = 1; (kund 1 huvudsökande, kund 2 medsökande)
--   2. Kör BEGIN; och lägg in kund 3 som medsökande på ansökan 1.
--   3. Kör samma SELECT som i steg 1 och kontrollera att ansökan 1 nu har tre sökande.
--   4. Kör ROLLBACK;.
-- Förväntat resultat: Raden sparas. Ansökan 1 har tre sökande
-- Prioritet:          Medel
-- =====================================================================
BEGIN;
INSERT INTO application_applicant (application_id, customer_id, applicant_role)
VALUES (1, 3, 'Medsökande');
SELECT application_id, customer_id, applicant_role FROM application_applicant WHERE application_id = 1;
ROLLBACK;

-- =====================================================================
-- Testfall-ID:        TC-09
-- Titel:              Fil större än 10 MB
-- Syfte:              Negativ test av datavalidering: fil större än 10 MB ska avvisas.
-- Krav:               KRAV-09 (se docs/krav.md)
-- Förvillkor:         Ansökan 1 och kund 1 finns
-- Testdata:           Fil på 10 485 761 byte (10 MB + 1)
-- Teststeg:
--   1. Kontrollera att ansökan 1 och kund 1 finns och att dokument 9 inte finns.
--   2. Lägg in dokument 9 för ansökan 1 med file_size_bytes = 10485761.
--   3. Läs felmeddelandet under Messages och kontrollera att villkoret är document_file_size_bytes_check.
--   4. Kontrollera att dokument 9 inte finns: SELECT document_id FROM document WHERE document_id = 9; (0 rader)
-- Förväntat resultat: Databasen avvisar raden: document_file_size_bytes_check
-- Prioritet:          Hög
-- =====================================================================
INSERT INTO document (document_id, application_id, document_type, file_name,
                      file_format, file_size_bytes, uploaded_by_customer_id)
VALUES (9, 1, 'Övrigt', 'for_stor.pdf', 'PDF', 10485761, 1);

-- =====================================================================
-- Testfall-ID:        TC-10
-- Titel:              Fil på exakt 10 MB
-- Syfte:              Positiv test av datavalidering: fil på exakt 10 MB ska accepteras.
-- Krav:               KRAV-09 (se docs/krav.md)
-- Förvillkor:         Ansökan 1 och kund 1 finns
-- Testdata:           Fil på 10 485 760 byte (exakt 10 MB)
-- Teststeg:
--   1. Kontrollera att ansökan 1 och kund 1 finns och att dokument 9 inte finns.
--   2. Kör BEGIN; och lägg in dokument 9 för ansökan 1 med file_size_bytes = 10485760.
--   3. Kör SELECT document_id, file_size_bytes, version, virus_scan_status FROM document WHERE document_id = 9; och kontrollera version 1 och status Ej skannad.
--   4. Kör ROLLBACK;.
-- Förväntat resultat: Raden sparas med version 1 och status Ej skannad
-- Prioritet:          Hög
-- =====================================================================
BEGIN;
INSERT INTO document (document_id, application_id, document_type, file_name,
                      file_format, file_size_bytes, uploaded_by_customer_id)
VALUES (9, 1, 'Övrigt', 'exakt_10mb.pdf', 'PDF', 10485760, 1);
SELECT document_id, file_size_bytes, version, virus_scan_status FROM document WHERE document_id = 9;
ROLLBACK;

-- =====================================================================
-- Testfall-ID:        TC-11
-- Titel:              Ta bort en ansökan som har kopplad data
-- Syfte:              Negativ test av referensintegritet: ta bort en ansökan som har kopplad data ska avvisas.
-- Krav:               KRAV-10 (se docs/krav.md)
-- Förvillkor:         Ansökan 1 har sökande, beslut och historik
-- Testdata:           DELETE av ansökan 1
-- Teststeg:
--   1. Kontrollera att ansökan 1 har sökande: SELECT COUNT(*) FROM application_applicant WHERE application_id = 1; (fler än 0)
--   2. Kör DELETE FROM application WHERE application_id = 1;.
--   3. Läs felmeddelandet under Messages och kontrollera att villkoret är application_applicant_application_id_fkey.
--   4. Kontrollera att ansökan 1 finns kvar: SELECT application_id FROM application WHERE application_id = 1; (1 rad)
-- Förväntat resultat: Databasen avvisar raderingen: application_applicant_application_id_fkey
-- Prioritet:          Hög
-- =====================================================================
DELETE FROM application WHERE application_id = 1;

-- =====================================================================
-- Testfall-ID:        TC-12
-- Titel:              Ta bort en kund i rätt ordning (gallring)
-- Syfte:              Positiv test av referensintegritet: ta bort en kund i rätt ordning (gallring) ska accepteras.
-- Krav:               KRAV-11 (se docs/krav.md)
-- Förvillkor:         Kund 16 har en rad i financial_info men ingen ansökan
-- Testdata:           DELETE av financial_info för kund 16, sedan av kunden
-- Teststeg:
--   1. Kontrollera att kund 16 inte har någon ansökan: SELECT COUNT(*) FROM application_applicant WHERE customer_id = 16; (0)
--   2. Kör BEGIN; och ta bort kund 16:s rad i financial_info.
--   3. Ta bort kund 16 i customer.
--   4. Kör SELECT COUNT(*) FROM customer; och kontrollera att 25 kunder finns kvar.
--   5. Kör ROLLBACK;.
-- Förväntat resultat: Båda raderingarna lyckas, 25 kunder finns kvar
-- Prioritet:          Medel
-- =====================================================================
BEGIN;
DELETE FROM financial_info WHERE customer_id = 16;
DELETE FROM customer WHERE customer_id = 16;
SELECT COUNT(*) AS antal_kunder FROM customer;
ROLLBACK;

-- =====================================================================
-- Testfall-ID:        TC-13
-- Titel:              Samma person godkänner ett lån över 5 MSEK två gånger
-- Syfte:              Negativ test av verksamhetsregler: samma person godkänner ett lån över 5 MSEK två gånger ska avvisas.
-- Krav:               KRAV-12 (se docs/krav.md)
-- Förvillkor:         Bostad 4 (7 000 000 kr) finns. Anställd 4 är senior handläggare
-- Testdata:           Ny ansökan 23 på 5 500 000 kr. Beslut där case_officer_id och senior_case_officer_id båda är 4
-- Teststeg:
--   1. Kontrollera att anställd 4 är senior handläggare: SELECT employee_id, role FROM employee WHERE employee_id = 4;
--   2. Kör BEGIN; och lägg in ansökan 23 på 5 500 000 kr för bostad 4.
--   3. Lägg in ett beslut för ansökan 23 där case_officer_id och senior_case_officer_id båda är 4.
--   4. Läs felmeddelandet under Messages och kontrollera att villkoret är decision_check1.
--   5. Kör ROLLBACK; och kontrollera att ansökan 23 inte finns.
-- Förväntat resultat: Databasen avvisar beslutet: decision_check1
-- Prioritet:          Hög
-- =====================================================================
BEGIN;
INSERT INTO application (application_id, property_id, loan_amount, down_payment)
VALUES (23, 4, 5500000, 1500000);
INSERT INTO decision (decision_id, application_id, decision,
                      case_officer_id, senior_case_officer_id)
VALUES (13, 23, 'Godkänd', 4, 4);
ROLLBACK;

-- =====================================================================
-- Testfall-ID:        TC-14
-- Titel:              Två olika personer godkänner ett lån över 5 MSEK
-- Syfte:              Positiv test av verksamhetsregler: två olika personer godkänner ett lån över 5 MSEK ska accepteras.
-- Krav:               KRAV-12 (se docs/krav.md)
-- Förvillkor:         Bostad 4 (7 000 000 kr) finns. Anställd 1 är handläggare och anställd 4 senior handläggare
-- Testdata:           Ny ansökan 23 på 5 500 000 kr. Beslut med handläggare 1 och senior 4
-- Teststeg:
--   1. Kontrollera att anställd 1 är handläggare och anställd 4 senior handläggare: SELECT employee_id, role FROM employee WHERE employee_id IN (1, 4);
--   2. Kör BEGIN; och lägg in ansökan 23 på 5 500 000 kr för bostad 4.
--   3. Lägg in ett beslut för ansökan 23 med handläggare 1 och senior 4.
--   4. Kör SELECT på application och decision för ansökan 23 och kontrollera att beslutet finns.
--   5. Kör ROLLBACK;.
-- Förväntat resultat: Beslutet sparas
-- Prioritet:          Hög
-- =====================================================================
BEGIN;
INSERT INTO application (application_id, property_id, loan_amount, down_payment)
VALUES (23, 4, 5500000, 1500000);
INSERT INTO decision (decision_id, application_id, decision,
                      case_officer_id, senior_case_officer_id)
VALUES (13, 23, 'Godkänd', 1, 4);
SELECT a.application_id, a.loan_amount, d.decision, d.case_officer_id, d.senior_case_officer_id
FROM application AS a
INNER JOIN decision AS d ON d.application_id = a.application_id
WHERE a.application_id = 23;
ROLLBACK;

