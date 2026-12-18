-- MortgageFlow – Testa dataintegritet
-- 14 testfall: ett negativt och ett positivt för vart och ett av de sju testområdena.
-- Kör ETT testfall i taget. Positiva testfall körs i en transaktion:
-- kör först fram till SELECT och se resultatet, kör sedan ROLLBACK separat.

SET search_path = mortgageflow;

-- =====================================================================
-- Testfall-ID:        TC-01
-- Titel:              Dubblett av kund-ID
-- Syfte:              Negativ test av primärnycklar: dubblett av kund-ID ska avvisas.
-- Krav:               MF-01: varje kund identifieras unikt (customer_pkey)
-- Förvillkor:         Kund 1 finns
-- Testdata:           Ny kund med customer_id = 1
-- Teststeg:
--   1. Kör INSERT i customer.
--   2. Läs felmeddelandet under Messages och kontrollera villkorets namn.
--   3. Kontrollera att ingen rad har ändrats.
-- Förväntat resultat: Databasen avvisar raden: customer_pkey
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
-- Krav:               MF-01: kundregistrering
-- Förvillkor:         Kund 27 finns inte
-- Testdata:           Ny kund med customer_id = 27, utan status och datum
-- Teststeg:
--   1. Kör BEGIN och INSERT i customer.
--   2. Kör SELECT och jämför resultatet med det förväntade.
--   3. Kör ROLLBACK så att testdatan återställs.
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
-- Krav:               MF-02/MF-04: en ansökan gäller en registrerad bostad
-- Förvillkor:         Bostad 999 finns inte
-- Testdata:           Ny ansökan med property_id = 999
-- Teststeg:
--   1. Kör INSERT i application.
--   2. Läs felmeddelandet under Messages och kontrollera villkorets namn.
--   3. Kontrollera att ingen rad har ändrats.
-- Förväntat resultat: Databasen avvisar raden: application_property_id_fkey
-- Prioritet:          Hög
-- =====================================================================
INSERT INTO application (application_id, property_id, loan_amount)
VALUES (23, 999, 2000000);

-- =====================================================================
-- Testfall-ID:        TC-04
-- Titel:              Ansökan för en befintlig bostad
-- Syfte:              Positiv test av främmande nycklar: ansökan för en befintlig bostad ska accepteras.
-- Krav:               MF-02: ny ansökan får status Ny
-- Förvillkor:         Bostad 16 finns
-- Testdata:           Ny ansökan för bostad 16, lånebelopp 1 kr (gränsvärde), utan status
-- Teststeg:
--   1. Kör BEGIN och INSERT i application.
--   2. Kör SELECT och jämför resultatet med det förväntade.
--   3. Kör ROLLBACK så att testdatan återställs.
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
-- Krav:               MF-01: kontaktuppgifter är obligatoriska
-- Förvillkor:         –
-- Testdata:           Ny kund utan email
-- Teststeg:
--   1. Kör INSERT i customer.
--   2. Läs felmeddelandet under Messages och kontrollera villkorets namn.
--   3. Kontrollera att ingen rad har ändrats.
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
-- Krav:               MF-01: telefon är frivilligt (uppgiftsminimering, GDPR)
-- Förvillkor:         –
-- Testdata:           Ny kund med phone = NULL
-- Teststeg:
--   1. Kör BEGIN och INSERT i customer.
--   2. Kör SELECT och jämför resultatet med det förväntade.
--   3. Kör ROLLBACK så att testdatan återställs.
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
-- Krav:               MF-02: en ansökan har en huvudsökande (one_main_applicant)
-- Förvillkor:         Ansökan 1 har huvudsökande kund 1
-- Testdata:           Kund 3 läggs till som huvudsökande på ansökan 1
-- Teststeg:
--   1. Kör INSERT i application_applicant.
--   2. Läs felmeddelandet under Messages och kontrollera villkorets namn.
--   3. Kontrollera att ingen rad har ändrats.
-- Förväntat resultat: Databasen avvisar raden: one_main_applicant
-- Prioritet:          Hög
-- =====================================================================
INSERT INTO application_applicant (application_id, customer_id, applicant_role)
VALUES (1, 3, 'Huvudsökande');

-- =====================================================================
-- Testfall-ID:        TC-08
-- Titel:              En andra medsökande på samma ansökan
-- Syfte:              Positiv test av unika värden: en andra medsökande på samma ansökan ska accepteras.
-- Krav:               MF-02: medsökande är tillåtna
-- Förvillkor:         Ansökan 1 har huvudsökande kund 1 och medsökande kund 2
-- Testdata:           Kund 3 läggs till som medsökande på ansökan 1
-- Teststeg:
--   1. Kör BEGIN och INSERT i application_applicant.
--   2. Kör SELECT och jämför resultatet med det förväntade.
--   3. Kör ROLLBACK så att testdatan återställs.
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
-- Krav:               Kravspecifikation (dokument): en fil får vara högst 10 MB
-- Förvillkor:         Ansökan 1 och kund 1 finns
-- Testdata:           Fil på 10 485 761 byte (10 MB + 1)
-- Teststeg:
--   1. Kör INSERT i document.
--   2. Läs felmeddelandet under Messages och kontrollera villkorets namn.
--   3. Kontrollera att ingen rad har ändrats.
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
-- Krav:               Kravspecifikation (dokument): en fil får vara högst 10 MB
-- Förvillkor:         Ansökan 1 och kund 1 finns
-- Testdata:           Fil på 10 485 760 byte (exakt 10 MB)
-- Teststeg:
--   1. Kör BEGIN och INSERT i document.
--   2. Kör SELECT och jämför resultatet med det förväntade.
--   3. Kör ROLLBACK så att testdatan återställs.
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
-- Krav:               MF-08: historik och beslut får inte försvinna (ON DELETE RESTRICT)
-- Förvillkor:         Ansökan 1 har sökande, beslut och historik
-- Testdata:           DELETE av ansökan 1
-- Teststeg:
--   1. Kör DELETE i application.
--   2. Läs felmeddelandet under Messages och kontrollera villkorets namn.
--   3. Kontrollera att ingen rad har ändrats.
-- Förväntat resultat: Databasen avvisar raderingen: application_applicant_application_id_fkey
-- Prioritet:          Hög
-- =====================================================================
DELETE FROM application WHERE application_id = 1;

-- =====================================================================
-- Testfall-ID:        TC-12
-- Titel:              Ta bort en kund i rätt ordning (gallring)
-- Syfte:              Positiv test av referensintegritet: ta bort en kund i rätt ordning (gallring) ska accepteras.
-- Krav:               MF-01 och GDPR: kund utan ärende ska kunna gallras
-- Förvillkor:         Kund 16 har en rad i financial_info men ingen ansökan
-- Testdata:           DELETE av financial_info för kund 16, sedan av kunden
-- Teststeg:
--   1. Kör BEGIN och DELETE i financial_info.
--   2. Kör SELECT och jämför resultatet med det förväntade.
--   3. Kör ROLLBACK så att testdatan återställs.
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
-- Krav:               MF-06: lån över 5 MSEK godkänns av två olika personer, handläggare och senior handläggare (fyraögonprincipen)
-- Förvillkor:         Bostad 4 (7 000 000 kr) finns. Anställd 4 är senior handläggare
-- Testdata:           Ny ansökan 23 på 5 500 000 kr. Beslut där case_officer_id och senior_case_officer_id båda är 4
-- Teststeg:
--   1. Kör BEGIN och INSERT i application (ny ansökan på 5 500 000 kr).
--   2. Kör INSERT i decision och läs felmeddelandet under Messages.
--   3. Kör ROLLBACK så att ansökan tas bort igen.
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
-- Krav:               MF-06: lån över 5 MSEK godkänns av två olika personer, handläggare och senior handläggare
-- Förvillkor:         Bostad 4 (7 000 000 kr) finns. Anställd 1 är handläggare och anställd 4 senior handläggare
-- Testdata:           Ny ansökan 23 på 5 500 000 kr. Beslut med handläggare 1 och senior 4
-- Teststeg:
--   1. Kör BEGIN, INSERT i application och INSERT i decision.
--   2. Kör SELECT och jämför resultatet med det förväntade.
--   3. Kör ROLLBACK så att testdatan återställs.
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

