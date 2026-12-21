# Testfall

Testfallen gäller dataintegritet och finns som SQL i `sql/05_integritetstester.sql`. Det finns ett negativt och ett positivt testfall för vart och ett av sju områden. Kraven finns i [krav.md](krav.md) och resultaten i [testresultat.md](testresultat.md).

## Översikt

| ID | Område | Typ | Titel | Krav |
|---|---|---|---|---|
| TC-01 | Primärnycklar | Negativ | Dubblett av kund-ID | KRAV-01 |
| TC-02 | Primärnycklar | Positiv | Ny kund med nytt ID | KRAV-01, KRAV-02 |
| TC-03 | Främmande nycklar | Negativ | Ansökan för en bostad som inte finns | KRAV-03 |
| TC-04 | Främmande nycklar | Positiv | Ansökan för en befintlig bostad | KRAV-03, KRAV-04 |
| TC-05 | Obligatoriska fält | Negativ | Kund utan e-post | KRAV-05 |
| TC-06 | Obligatoriska fält | Positiv | Kund utan telefonnummer | KRAV-06 |
| TC-07 | Unika värden | Negativ | En andra huvudsökande på samma ansökan | KRAV-07 |
| TC-08 | Unika värden | Positiv | En andra medsökande på samma ansökan | KRAV-08 |
| TC-09 | Datavalidering | Negativ | Fil större än 10 MB | KRAV-09 |
| TC-10 | Datavalidering | Positiv | Fil på exakt 10 MB | KRAV-09 |
| TC-11 | Referensintegritet | Negativ | Ta bort en ansökan som har kopplad data | KRAV-10 |
| TC-12 | Referensintegritet | Positiv | Ta bort en kund i rätt ordning (gallring) | KRAV-11 |
| TC-13 | Verksamhetsregler | Negativ | Samma person godkänner ett lån över 5 MSEK två gånger | KRAV-12 |
| TC-14 | Verksamhetsregler | Positiv | Två olika personer godkänner ett lån över 5 MSEK | KRAV-12 |

## Testfall i detalj

### TC-01 – Dubblett av kund-ID

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-01 |
| Titel | Dubblett av kund-ID |
| Syfte | Negativ test av primärnycklar: dubblett av kund-ID ska avvisas. |
| Krav | KRAV-01 |
| Förvillkor | Kund 1 finns |
| Testdata | Ny kund med customer_id = 1 |
| Teststeg | 1. Kontrollera att kund 1 finns: `SELECT customer_id FROM customer WHERE customer_id = 1;` (1 rad)<br>2. Lägg in en ny kund med customer_id = 1.<br>3. Läs felmeddelandet under Messages och kontrollera att villkoret är customer_pkey.<br>4. Kontrollera att antalet kunder inte har ändrats: `SELECT COUNT(*) FROM customer;` (26) |
| Förväntat resultat | Databasen avvisar raden eftersom kund-ID 1 redan finns (customer_pkey) |
| Prioritet | Hög |

### TC-02 – Ny kund med nytt ID

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-02 |
| Titel | Ny kund med nytt ID |
| Syfte | Positiv test av primärnycklar: ny kund med nytt ID ska accepteras. |
| Krav | KRAV-01, KRAV-02 |
| Förvillkor | Kund 27 finns inte |
| Testdata | Ny kund med customer_id = 27, utan status och datum |
| Teststeg | 1. Kontrollera att kund 27 inte finns: `SELECT customer_id FROM customer WHERE customer_id = 27;` (0 rader)<br>2. Kör `BEGIN;` och lägg in kund 27 utan status och datum.<br>3. Kör `SELECT customer_id, status, created_date FROM customer WHERE customer_id = 27;` och kontrollera att status är Aktiv och datumet är dagens.<br>4. Kör `ROLLBACK;`. |
| Förväntat resultat | Raden sparas. Status blir Aktiv och created_date dagens datum (DEFAULT) |
| Prioritet | Medel |

### TC-03 – Ansökan för en bostad som inte finns

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-03 |
| Titel | Ansökan för en bostad som inte finns |
| Syfte | Negativ test av främmande nycklar: ansökan för en bostad som inte finns ska avvisas. |
| Krav | KRAV-03 |
| Förvillkor | Bostad 999 finns inte |
| Testdata | Ny ansökan med property_id = 999 |
| Teststeg | 1. Kontrollera att bostad 999 inte finns: `SELECT property_id FROM property WHERE property_id = 999;` (0 rader)<br>2. Lägg in ansökan 23 med property_id = 999.<br>3. Läs felmeddelandet under Messages och kontrollera att villkoret är application_property_id_fkey.<br>4. Kontrollera att ansökan 23 inte finns: `SELECT application_id FROM application WHERE application_id = 23;` (0 rader) |
| Förväntat resultat | Databasen avvisar raden: application_property_id_fkey |
| Prioritet | Hög |

### TC-04 – Ansökan för en befintlig bostad

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-04 |
| Titel | Ansökan för en befintlig bostad |
| Syfte | Positiv test av främmande nycklar: ansökan för en befintlig bostad ska accepteras. |
| Krav | KRAV-03, KRAV-04 |
| Förvillkor | Bostad 16 finns |
| Testdata | Ny ansökan för bostad 16, lånebelopp 1 kr (gränsvärde), utan status |
| Teststeg | 1. Kontrollera att bostad 16 finns: `SELECT property_id FROM property WHERE property_id = 16;` (1 rad)<br>2. Kör `BEGIN;` och lägg in ansökan 23 för bostad 16 med lånebelopp 1 kr, utan status.<br>3. Kör `SELECT application_id, property_id, loan_amount, status FROM application WHERE application_id = 23;` och kontrollera att status är Ny.<br>4. Kör `ROLLBACK;`. |
| Förväntat resultat | Raden sparas med status Ny (DEFAULT) |
| Prioritet | Medel |

### TC-05 – Kund utan e-post

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-05 |
| Titel | Kund utan e-post |
| Syfte | Negativ test av obligatoriska fält: kund utan e-post ska avvisas. |
| Krav | KRAV-05 |
| Förvillkor | Kund 27 finns inte |
| Testdata | Ny kund utan email |
| Teststeg | 1. Kontrollera att kund 27 inte finns: `SELECT customer_id FROM customer WHERE customer_id = 27;` (0 rader)<br>2. Lägg in kund 27 utan e-postadress.<br>3. Läs felmeddelandet under Messages och kontrollera att det gäller NOT NULL i kolumnen email.<br>4. Kontrollera att kund 27 fortfarande inte finns (samma SELECT som i steg 1). |
| Förväntat resultat | Databasen avvisar raden: NOT NULL i email |
| Prioritet | Hög |

### TC-06 – Kund utan telefonnummer

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-06 |
| Titel | Kund utan telefonnummer |
| Syfte | Positiv test av obligatoriska fält: kund utan telefonnummer ska accepteras. |
| Krav | KRAV-06 |
| Förvillkor | Kund 27 finns inte |
| Testdata | Ny kund med phone = NULL |
| Teststeg | 1. Kontrollera att kund 27 inte finns: `SELECT customer_id FROM customer WHERE customer_id = 27;` (0 rader)<br>2. Kör `BEGIN;` och lägg in kund 27 med phone = NULL.<br>3. Kör `SELECT customer_id, phone FROM customer WHERE customer_id = 27;` och kontrollera att raden finns och att phone är tomt.<br>4. Kör `ROLLBACK;`. |
| Förväntat resultat | Raden sparas |
| Prioritet | Låg |

### TC-07 – En andra huvudsökande på samma ansökan

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-07 |
| Titel | En andra huvudsökande på samma ansökan |
| Syfte | Negativ test av unika värden: en andra huvudsökande på samma ansökan ska avvisas. |
| Krav | KRAV-07 |
| Förvillkor | Ansökan 1 har huvudsökande kund 1 |
| Testdata | Kund 3 läggs till som huvudsökande på ansökan 1 |
| Teststeg | 1. Kontrollera sökandena på ansökan 1: `SELECT customer_id, applicant_role FROM application_applicant WHERE application_id = 1;` (kund 1 är huvudsökande)<br>2. Lägg in kund 3 som huvudsökande på ansökan 1.<br>3. Läs felmeddelandet under Messages och kontrollera att villkoret är one_main_applicant.<br>4. Kör samma SELECT som i steg 1 och kontrollera att ingenting har ändrats. |
| Förväntat resultat | Databasen avvisar raden: one_main_applicant |
| Prioritet | Hög |

### TC-08 – En andra medsökande på samma ansökan

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-08 |
| Titel | En andra medsökande på samma ansökan |
| Syfte | Positiv test av unika värden: en andra medsökande på samma ansökan ska accepteras. |
| Krav | KRAV-08 |
| Förvillkor | Ansökan 1 har huvudsökande kund 1 och medsökande kund 2 |
| Testdata | Kund 3 läggs till som medsökande på ansökan 1 |
| Teststeg | 1. Kontrollera sökandena på ansökan 1: `SELECT customer_id, applicant_role FROM application_applicant WHERE application_id = 1;` (kund 1 huvudsökande, kund 2 medsökande)<br>2. Kör `BEGIN;` och lägg in kund 3 som medsökande på ansökan 1.<br>3. Kör samma SELECT som i steg 1 och kontrollera att ansökan 1 nu har tre sökande.<br>4. Kör `ROLLBACK;`. |
| Förväntat resultat | Raden sparas. Ansökan 1 har tre sökande |
| Prioritet | Medel |

### TC-09 – Fil större än 10 MB

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-09 |
| Titel | Fil större än 10 MB |
| Syfte | Negativ test av datavalidering: fil större än 10 MB ska avvisas. |
| Krav | KRAV-09 |
| Förvillkor | Ansökan 1 och kund 1 finns |
| Testdata | Fil på 10 485 761 byte (10 MB + 1) |
| Teststeg | 1. Kontrollera att ansökan 1 och kund 1 finns och att dokument 9 inte finns.<br>2. Lägg in dokument 9 för ansökan 1 med file_size_bytes = 10485761.<br>3. Läs felmeddelandet under Messages och kontrollera att villkoret är document_file_size_bytes_check.<br>4. Kontrollera att dokument 9 inte finns: `SELECT document_id FROM document WHERE document_id = 9;` (0 rader) |
| Förväntat resultat | Databasen avvisar raden: document_file_size_bytes_check |
| Prioritet | Hög |

### TC-10 – Fil på exakt 10 MB

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-10 |
| Titel | Fil på exakt 10 MB |
| Syfte | Positiv test av datavalidering: fil på exakt 10 MB ska accepteras. |
| Krav | KRAV-09 |
| Förvillkor | Ansökan 1 och kund 1 finns |
| Testdata | Fil på 10 485 760 byte (exakt 10 MB) |
| Teststeg | 1. Kontrollera att ansökan 1 och kund 1 finns och att dokument 9 inte finns.<br>2. Kör `BEGIN;` och lägg in dokument 9 för ansökan 1 med file_size_bytes = 10485760.<br>3. Kör `SELECT document_id, file_size_bytes, version, virus_scan_status FROM document WHERE document_id = 9;` och kontrollera version 1 och status Ej skannad.<br>4. Kör `ROLLBACK;`. |
| Förväntat resultat | Raden sparas med version 1 och status Ej skannad |
| Prioritet | Hög |

### TC-11 – Ta bort en ansökan som har kopplad data

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-11 |
| Titel | Ta bort en ansökan som har kopplad data |
| Syfte | Negativ test av referensintegritet: ta bort en ansökan som har kopplad data ska avvisas. |
| Krav | KRAV-10 |
| Förvillkor | Ansökan 1 har sökande, beslut och historik |
| Testdata | DELETE av ansökan 1 |
| Teststeg | 1. Kontrollera att ansökan 1 har sökande: `SELECT COUNT(*) FROM application_applicant WHERE application_id = 1;` (fler än 0)<br>2. Kör `DELETE FROM application WHERE application_id = 1;`.<br>3. Läs felmeddelandet under Messages och kontrollera att villkoret är application_applicant_application_id_fkey.<br>4. Kontrollera att ansökan 1 finns kvar: `SELECT application_id FROM application WHERE application_id = 1;` (1 rad) |
| Förväntat resultat | Databasen avvisar raderingen: application_applicant_application_id_fkey |
| Prioritet | Hög |

### TC-12 – Ta bort en kund i rätt ordning (gallring)

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-12 |
| Titel | Ta bort en kund i rätt ordning (gallring) |
| Syfte | Positiv test av referensintegritet: ta bort en kund i rätt ordning (gallring) ska accepteras. |
| Krav | KRAV-11 |
| Förvillkor | Kund 16 har en rad i financial_info men ingen ansökan |
| Testdata | DELETE av financial_info för kund 16, sedan av kunden |
| Teststeg | 1. Kontrollera att kund 16 inte har någon ansökan: `SELECT COUNT(*) FROM application_applicant WHERE customer_id = 16;` (0)<br>2. Kör `BEGIN;` och ta bort kund 16:s rad i financial_info.<br>3. Ta bort kund 16 i customer.<br>4. Kör `SELECT COUNT(*) FROM customer;` och kontrollera att 25 kunder finns kvar.<br>5. Kör `ROLLBACK;`. |
| Förväntat resultat | Båda raderingarna lyckas, 25 kunder finns kvar |
| Prioritet | Medel |

### TC-13 – Samma person godkänner ett lån över 5 MSEK två gånger

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-13 |
| Titel | Samma person godkänner ett lån över 5 MSEK två gånger |
| Syfte | Negativ test av verksamhetsregler: samma person godkänner ett lån över 5 MSEK två gånger ska avvisas. |
| Krav | KRAV-12 |
| Förvillkor | Bostad 4 (7 000 000 kr) finns. Anställd 4 är senior handläggare |
| Testdata | Ny ansökan 23 på 5 500 000 kr. Beslut där case_officer_id och senior_case_officer_id båda är 4 |
| Teststeg | 1. Kontrollera att anställd 4 är senior handläggare: `SELECT employee_id, role FROM employee WHERE employee_id = 4;`<br>2. Kör `BEGIN;` och lägg in ansökan 23 på 5 500 000 kr för bostad 4.<br>3. Lägg in ett beslut för ansökan 23 där case_officer_id och senior_case_officer_id båda är 4.<br>4. Läs felmeddelandet under Messages och kontrollera att villkoret är decision_check1.<br>5. Kör `ROLLBACK;` och kontrollera att ansökan 23 inte finns. |
| Förväntat resultat | Databasen avvisar beslutet: decision_check1 |
| Prioritet | Hög |

### TC-14 – Två olika personer godkänner ett lån över 5 MSEK

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-14 |
| Titel | Två olika personer godkänner ett lån över 5 MSEK |
| Syfte | Positiv test av verksamhetsregler: två olika personer godkänner ett lån över 5 MSEK ska accepteras. |
| Krav | KRAV-12 |
| Förvillkor | Bostad 4 (7 000 000 kr) finns. Anställd 1 är handläggare och anställd 4 senior handläggare |
| Testdata | Ny ansökan 23 på 5 500 000 kr. Beslut med handläggare 1 och senior 4 |
| Teststeg | 1. Kontrollera att anställd 1 är handläggare och anställd 4 senior handläggare: `SELECT employee_id, role FROM employee WHERE employee_id IN (1, 4);`<br>2. Kör `BEGIN;` och lägg in ansökan 23 på 5 500 000 kr för bostad 4.<br>3. Lägg in ett beslut för ansökan 23 med handläggare 1 och senior 4.<br>4. Kör SELECT på application och decision för ansökan 23 och kontrollera att beslutet finns.<br>5. Kör `ROLLBACK;`. |
| Förväntat resultat | Beslutet sparas |
| Prioritet | Hög |

