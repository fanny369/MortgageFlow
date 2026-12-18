# Testfall

Testfallen gäller dataintegritet och finns som SQL i `sql/05_integritetstester.sql`. Det finns ett negativt och ett positivt testfall för vart och ett av sju områden. Resultaten finns i [testresultat.md](testresultat.md).

## Översikt

| ID | Område | Typ | Titel |
|---|---|---|---|
| TC-01 | Primärnycklar | Negativ | Dubblett av kund-ID |
| TC-02 | Primärnycklar | Positiv | Ny kund med nytt ID |
| TC-03 | Främmande nycklar | Negativ | Ansökan för en bostad som inte finns |
| TC-04 | Främmande nycklar | Positiv | Ansökan för en befintlig bostad |
| TC-05 | Obligatoriska fält | Negativ | Kund utan e-post |
| TC-06 | Obligatoriska fält | Positiv | Kund utan telefonnummer |
| TC-07 | Unika värden | Negativ | En andra huvudsökande på samma ansökan |
| TC-08 | Unika värden | Positiv | En andra medsökande på samma ansökan |
| TC-09 | Datavalidering | Negativ | Fil större än 10 MB |
| TC-10 | Datavalidering | Positiv | Fil på exakt 10 MB |
| TC-11 | Referensintegritet | Negativ | Ta bort en ansökan som har kopplad data |
| TC-12 | Referensintegritet | Positiv | Ta bort en kund i rätt ordning (gallring) |
| TC-13 | Verksamhetsregler | Negativ | Samma person godkänner ett lån över 5 MSEK två gånger |
| TC-14 | Verksamhetsregler | Positiv | Två olika personer godkänner ett lån över 5 MSEK |

## Testfall i detalj

### TC-01 – Dubblett av kund-ID

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-01 |
| Titel | Dubblett av kund-ID |
| Syfte | Negativ test av primärnycklar: dubblett av kund-ID ska avvisas. |
| Krav | MF-01: varje kund identifieras unikt (customer_pkey) |
| Förvillkor | Kund 1 finns |
| Testdata | Ny kund med customer_id = 1 |
| Teststeg | 1. Kör INSERT i customer.<br>2. Läs felmeddelandet under Messages och kontrollera villkorets namn.<br>3. Kontrollera att ingen rad har ändrats. |
| Förväntat resultat | Databasen avvisar raden: customer_pkey |
| Prioritet | Hög |

### TC-02 – Ny kund med nytt ID

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-02 |
| Titel | Ny kund med nytt ID |
| Syfte | Positiv test av primärnycklar: ny kund med nytt ID ska accepteras. |
| Krav | MF-01: kundregistrering |
| Förvillkor | Kund 27 finns inte |
| Testdata | Ny kund med customer_id = 27, utan status och datum |
| Teststeg | 1. Kör BEGIN och INSERT i customer.<br>2. Kör SELECT och jämför resultatet med det förväntade.<br>3. Kör ROLLBACK så att testdatan återställs. |
| Förväntat resultat | Raden sparas. Status blir Aktiv och created_date dagens datum (DEFAULT) |
| Prioritet | Medel |

### TC-03 – Ansökan för en bostad som inte finns

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-03 |
| Titel | Ansökan för en bostad som inte finns |
| Syfte | Negativ test av främmande nycklar: ansökan för en bostad som inte finns ska avvisas. |
| Krav | MF-02/MF-04: en ansökan gäller en registrerad bostad |
| Förvillkor | Bostad 999 finns inte |
| Testdata | Ny ansökan med property_id = 999 |
| Teststeg | 1. Kör INSERT i application.<br>2. Läs felmeddelandet under Messages och kontrollera villkorets namn.<br>3. Kontrollera att ingen rad har ändrats. |
| Förväntat resultat | Databasen avvisar raden: application_property_id_fkey |
| Prioritet | Hög |

### TC-04 – Ansökan för en befintlig bostad

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-04 |
| Titel | Ansökan för en befintlig bostad |
| Syfte | Positiv test av främmande nycklar: ansökan för en befintlig bostad ska accepteras. |
| Krav | MF-02: ny ansökan får status Ny |
| Förvillkor | Bostad 16 finns |
| Testdata | Ny ansökan för bostad 16, lånebelopp 1 kr (gränsvärde), utan status |
| Teststeg | 1. Kör BEGIN och INSERT i application.<br>2. Kör SELECT och jämför resultatet med det förväntade.<br>3. Kör ROLLBACK så att testdatan återställs. |
| Förväntat resultat | Raden sparas med status Ny (DEFAULT) |
| Prioritet | Medel |

### TC-05 – Kund utan e-post

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-05 |
| Titel | Kund utan e-post |
| Syfte | Negativ test av obligatoriska fält: kund utan e-post ska avvisas. |
| Krav | MF-01: kontaktuppgifter är obligatoriska |
| Förvillkor | – |
| Testdata | Ny kund utan email |
| Teststeg | 1. Kör INSERT i customer.<br>2. Läs felmeddelandet under Messages och kontrollera villkorets namn.<br>3. Kontrollera att ingen rad har ändrats. |
| Förväntat resultat | Databasen avvisar raden: NOT NULL i email |
| Prioritet | Hög |

### TC-06 – Kund utan telefonnummer

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-06 |
| Titel | Kund utan telefonnummer |
| Syfte | Positiv test av obligatoriska fält: kund utan telefonnummer ska accepteras. |
| Krav | MF-01: telefon är frivilligt (uppgiftsminimering, GDPR) |
| Förvillkor | – |
| Testdata | Ny kund med phone = NULL |
| Teststeg | 1. Kör BEGIN och INSERT i customer.<br>2. Kör SELECT och jämför resultatet med det förväntade.<br>3. Kör ROLLBACK så att testdatan återställs. |
| Förväntat resultat | Raden sparas |
| Prioritet | Låg |

### TC-07 – En andra huvudsökande på samma ansökan

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-07 |
| Titel | En andra huvudsökande på samma ansökan |
| Syfte | Negativ test av unika värden: en andra huvudsökande på samma ansökan ska avvisas. |
| Krav | MF-02: en ansökan har en huvudsökande (one_main_applicant) |
| Förvillkor | Ansökan 1 har huvudsökande kund 1 |
| Testdata | Kund 3 läggs till som huvudsökande på ansökan 1 |
| Teststeg | 1. Kör INSERT i application_applicant.<br>2. Läs felmeddelandet under Messages och kontrollera villkorets namn.<br>3. Kontrollera att ingen rad har ändrats. |
| Förväntat resultat | Databasen avvisar raden: one_main_applicant |
| Prioritet | Hög |

### TC-08 – En andra medsökande på samma ansökan

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-08 |
| Titel | En andra medsökande på samma ansökan |
| Syfte | Positiv test av unika värden: en andra medsökande på samma ansökan ska accepteras. |
| Krav | MF-02: medsökande är tillåtna |
| Förvillkor | Ansökan 1 har huvudsökande kund 1 och medsökande kund 2 |
| Testdata | Kund 3 läggs till som medsökande på ansökan 1 |
| Teststeg | 1. Kör BEGIN och INSERT i application_applicant.<br>2. Kör SELECT och jämför resultatet med det förväntade.<br>3. Kör ROLLBACK så att testdatan återställs. |
| Förväntat resultat | Raden sparas. Ansökan 1 har tre sökande |
| Prioritet | Medel |

### TC-09 – Fil större än 10 MB

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-09 |
| Titel | Fil större än 10 MB |
| Syfte | Negativ test av datavalidering: fil större än 10 MB ska avvisas. |
| Krav | Kravspecifikation (dokument): en fil får vara högst 10 MB |
| Förvillkor | Ansökan 1 och kund 1 finns |
| Testdata | Fil på 10 485 761 byte (10 MB + 1) |
| Teststeg | 1. Kör INSERT i document.<br>2. Läs felmeddelandet under Messages och kontrollera villkorets namn.<br>3. Kontrollera att ingen rad har ändrats. |
| Förväntat resultat | Databasen avvisar raden: document_file_size_bytes_check |
| Prioritet | Hög |

### TC-10 – Fil på exakt 10 MB

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-10 |
| Titel | Fil på exakt 10 MB |
| Syfte | Positiv test av datavalidering: fil på exakt 10 MB ska accepteras. |
| Krav | Kravspecifikation (dokument): en fil får vara högst 10 MB |
| Förvillkor | Ansökan 1 och kund 1 finns |
| Testdata | Fil på 10 485 760 byte (exakt 10 MB) |
| Teststeg | 1. Kör BEGIN och INSERT i document.<br>2. Kör SELECT och jämför resultatet med det förväntade.<br>3. Kör ROLLBACK så att testdatan återställs. |
| Förväntat resultat | Raden sparas med version 1 och status Ej skannad |
| Prioritet | Hög |

### TC-11 – Ta bort en ansökan som har kopplad data

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-11 |
| Titel | Ta bort en ansökan som har kopplad data |
| Syfte | Negativ test av referensintegritet: ta bort en ansökan som har kopplad data ska avvisas. |
| Krav | MF-08: historik och beslut får inte försvinna (ON DELETE RESTRICT) |
| Förvillkor | Ansökan 1 har sökande, beslut och historik |
| Testdata | DELETE av ansökan 1 |
| Teststeg | 1. Kör DELETE i application.<br>2. Läs felmeddelandet under Messages och kontrollera villkorets namn.<br>3. Kontrollera att ingen rad har ändrats. |
| Förväntat resultat | Databasen avvisar raderingen: application_applicant_application_id_fkey |
| Prioritet | Hög |

### TC-12 – Ta bort en kund i rätt ordning (gallring)

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-12 |
| Titel | Ta bort en kund i rätt ordning (gallring) |
| Syfte | Positiv test av referensintegritet: ta bort en kund i rätt ordning (gallring) ska accepteras. |
| Krav | MF-01 och GDPR: kund utan ärende ska kunna gallras |
| Förvillkor | Kund 16 har en rad i financial_info men ingen ansökan |
| Testdata | DELETE av financial_info för kund 16, sedan av kunden |
| Teststeg | 1. Kör BEGIN och DELETE i financial_info.<br>2. Kör SELECT och jämför resultatet med det förväntade.<br>3. Kör ROLLBACK så att testdatan återställs. |
| Förväntat resultat | Båda raderingarna lyckas, 25 kunder finns kvar |
| Prioritet | Medel |

### TC-13 – Samma person godkänner ett lån över 5 MSEK två gånger

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-13 |
| Titel | Samma person godkänner ett lån över 5 MSEK två gånger |
| Syfte | Negativ test av verksamhetsregler: samma person godkänner ett lån över 5 MSEK två gånger ska avvisas. |
| Krav | MF-06: lån över 5 MSEK godkänns av två olika personer, handläggare och senior handläggare (fyraögonprincipen) |
| Förvillkor | Bostad 4 (7 000 000 kr) finns. Anställd 4 är senior handläggare |
| Testdata | Ny ansökan 23 på 5 500 000 kr. Beslut där case_officer_id och senior_case_officer_id båda är 4 |
| Teststeg | 1. Kör BEGIN och INSERT i application (ny ansökan på 5 500 000 kr).<br>2. Kör INSERT i decision och läs felmeddelandet under Messages.<br>3. Kör ROLLBACK så att ansökan tas bort igen. |
| Förväntat resultat | Databasen avvisar beslutet: decision_check1 |
| Prioritet | Hög |

### TC-14 – Två olika personer godkänner ett lån över 5 MSEK

| Fält | Innehåll |
|---|---|
| Testfall-ID | TC-14 |
| Titel | Två olika personer godkänner ett lån över 5 MSEK |
| Syfte | Positiv test av verksamhetsregler: två olika personer godkänner ett lån över 5 MSEK ska accepteras. |
| Krav | MF-06: lån över 5 MSEK godkänns av två olika personer, handläggare och senior handläggare |
| Förvillkor | Bostad 4 (7 000 000 kr) finns. Anställd 1 är handläggare och anställd 4 senior handläggare |
| Testdata | Ny ansökan 23 på 5 500 000 kr. Beslut med handläggare 1 och senior 4 |
| Teststeg | 1. Kör BEGIN, INSERT i application och INSERT i decision.<br>2. Kör SELECT och jämför resultatet med det förväntade.<br>3. Kör ROLLBACK så att testdatan återställs. |
| Förväntat resultat | Beslutet sparas |
| Prioritet | Hög |

