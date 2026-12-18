# Testresultat

Testerna kördes i pgAdmin 4 mot PostgreSQL 18 i december 2026. Testfallen beskrivs i [testfall.md](testfall.md).

## Dataintegritet

| ID | Område | Typ | Titel | Faktiskt resultat | Status |
|---|---|---|---|---|---|
| TC-01 | Primärnycklar | Negativ | Dubblett av kund-ID | Fel: customer_pkey. Nyckeln (customer_id)=(1) existerar redan | Godkänd |
| TC-02 | Primärnycklar | Positiv | Ny kund med nytt ID | Raden sparades: status Aktiv, created_date 2026-12-14 | Godkänd |
| TC-03 | Främmande nycklar | Negativ | Ansökan för en bostad som inte finns | Fel: appliacation_property_id_fkey. Nyckel (property_id)=(999) finns inte i tabellen property. Se observation nedan och BUG-03 | Godkänd |
| TC-04 | Främmande nycklar | Positiv | Ansökan för en befintlig bostad | Raden sparades: ansökan 23, lånebelopp 1,00, status Ny | Godkänd |
| TC-05 | Obligatoriska fält | Negativ | Kund utan e-post | Fel: NOT NULL i kolumnen email (SQL state 23502) | Godkänd |
| TC-06 | Obligatoriska fält | Positiv | Kund utan telefonnummer | Raden sparades med phone = NULL | Godkänd |
| TC-07 | Unika värden | Negativ | En andra huvudsökande på samma ansökan | Fel: one_main_applicant. Nyckeln (application_id)=(1) existerar redan | Godkänd |
| TC-08 | Unika värden | Positiv | En andra medsökande på samma ansökan | Raden sparades: ansökan 1 har en huvudsökande och två medsökande | Godkänd |
| TC-09 | Datavalidering | Negativ | Fil större än 10 MB | Fel: document_file_size_bytes_check | Godkänd |
| TC-10 | Datavalidering | Positiv | Fil på exakt 10 MB | Raden sparades: 10 485 760 byte, version 1, Ej skannad | Godkänd |
| TC-11 | Referensintegritet | Negativ | Ta bort en ansökan som har kopplad data | Fel: RESTRICT på application_applicant_application_id_fkey (SQL state 23001) | Godkänd |
| TC-12 | Referensintegritet | Positiv | Ta bort en kund i rätt ordning (gallring) | Båda raderingarna lyckades, 25 kunder kvar | Godkänd |
| TC-13 | Verksamhetsregler | Negativ | Samma person godkänner ett lån över 5 MSEK två gånger | Fel: decision_check1. Misslyckad rad innehåller case_officer_id 4 och senior_case_officer_id 4 | Godkänd |
| TC-14 | Verksamhetsregler | Positiv | Två olika personer godkänner ett lån över 5 MSEK | Beslutet sparades med handläggare 1 och senior 4 | Godkänd |

**Observation vid TC-03.** Felmeddelandet namngav villkoret appliacation_property_id_fkey i stället för application_property_id_fkey. Tabellen hade först skapats med det felstavade namnet appliacation och sedan döpts om. När en tabell döps om behåller villkoren sina gamla namn. Funktionen påverkades inte, men namnen stämde inte med dokumentationen. Alla elva villkor döptes därför om med ALTER TABLE ... RENAME CONSTRAINT.

**Observation vid TC-13 och TC-14.** Villkoret decision_check1 kontrollerar bara att handläggare och senior handläggare är olika personer. Att ett lån över 5 MSEK alltid måste ha en senior handläggare kan databasen inte kontrollera, eftersom lånebeloppet finns i en annan tabell. Den regeln testas i stället med en kontrollfråga (Q13 i `sql/04_fragor.sql`).

## Transaktioner

SQL: `sql/06_transaktioner.sql`

| Transaktion | Tabeller | Avslutas med | Resultat |
|---|---|---|---|
| 1 | application, decision, application_history | COMMIT | Godkänd |
| 2 | application, application_history, decision | ROLLBACK | Godkänd |
| 3 | document, application, application_history | ROLLBACK TO SAVEPOINT, COMMIT | Godkänd |

## Behörigheter

SQL: `sql/08_behorighetstester.sql`. Varje test kördes inloggad som användaren.

| Test | Användare | Åtgärd | Förväntat resultat | Faktiskt resultat |
|---|---|---|---|---|
| BT-02 | anna_berg | Läsa kunder | 26 rader | Som förväntat |
| BT-03 | anna_berg | Radera kund | Rättighet saknas | Som förväntat |
| BT-04 | anna_berg | Ändra beslut | Rättighet saknas | Som förväntat |
| BT-05 | anna_berg | DROP TABLE document | Måste vara ägare | Som förväntat |
| BT-07 | erik_lund | Ändra beslut | UPDATE 1 | Som förväntat |
| BT-08 | erik_lund | Radera beslut | Rättighet saknas | Som förväntat |
| BT-10 | alex_utvecklare | Antal kunder per ort | Resultat visas | Som förväntat |
| BT-11 | alex_utvecklare | Läsa personnummer | Rättighet saknas | Som förväntat |
| BT-12 | alex_utvecklare | Läsa financial_info | Rättighet saknas | Som förväntat |
| BT-13 | alex_utvecklare | Skapa tabell | CREATE TABLE | Som förväntat |
| BT-15 | alex_utvecklare | ALTER TABLE application | Måste vara ägare | Som förväntat |
| BT-16 | alex_utvecklare | Ändra ansökan | Rättighet saknas | Som förväntat |
| BT-18 | kim_testare | Radera testdata | DELETE 1 | Som förväntat |
| BT-19 | kim_testare | ALTER TABLE customer | Måste vara ägare | Som förväntat |
| BT-20 | kim_testare | Skapa tabell | Rättighet saknas för schemat | Som förväntat |

### Ändrade behörigheter

| Scenario | Före | Förändring | Efter | Verifiering |
|---|---|---|---|---|
| 1. Ny arbetsuppgift (GRANT) | alex_utvecklare kan bara läsa document | `GRANT UPDATE ON document TO alex_utvecklare` | Alex kan uppdatera document | Alex uppdaterar virusskanningens status: UPDATE 1 |
| 2. Behöver inte längre uppdatera (REVOKE) | Alex kan uppdatera document | `REVOKE UPDATE ON document FROM alex_utvecklare` | Alex kan bara läsa document | Samma UPDATE ger: rättighet saknas |
| 3. Byter arbetsroll | anna_berg är medlem i mf_handlaggare och kan inte ändra beslut | `GRANT mf_senior TO anna_berg` och `REVOKE mf_handlaggare FROM anna_berg` | Anna är medlem i mf_senior | Anna ändrar ett beslut: UPDATE 1 |
| 4. Avslutar uppdraget | lars_dahl kan logga in och är medlem i mf_handlaggare | `ALTER ROLE lars_dahl NOLOGIN` och `REVOKE mf_handlaggare FROM lars_dahl` | Kontot kan inte logga in och har ingen roll | Inloggning i pgAdmin nekas: rollen får inte logga in |

## Datumkontroller

SQL: `sql/09_datumkontroll.sql`

| Körning | Resultat |
|---|---|
| Första versionen av testdatan | Sammanlagt 16 avvikande rader i de fem kontrollerna |
| Efter rättad testdata | 0 rader i alla fem kontrollerna |

