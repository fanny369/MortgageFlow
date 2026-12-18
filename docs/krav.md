# Krav

## Verksamhetsprocesser

Uppgiften beskrev åtta processer. Tabellen visar vilken information varje process behöver och var den lagras.

| ID | Verksamhetsprocess | Information som behöver lagras | Tabell |
|---|---|---|---|
| MF-01 | Kundregistrering | Personnummer, namn, kontaktuppgifter, adress, civilstånd, status | customer |
| MF-02 | Bolåneansökan | Lånebelopp, kontantinsats, datum, status, vilka som söker och deras roll, inskickade dokument | application, application_applicant, document |
| MF-03 | Ekonomiska uppgifter | Anställningsform, arbetsgivare, årsinkomst, utgifter, övriga skulder | financial_info |
| MF-04 | Bostadsinformation | Typ av bostad, adress, marknadsvärde | property |
| MF-05 | Kreditbedömning | Kreditvärdighet, betalningsanmärkningar, skuldsaldo, taxerad inkomst, skuldkvot, belåningsgrad, riskklass | credit_assessment |
| MF-06 | Beslut | Beslut (godkänd, avslagen, komplettering), orsak, handläggare, senior handläggare, datum | decision, employee |
| MF-07 | Åtkomsthantering | Anställda och deras roller i verksamheten. Behörigheterna i databasen hanteras med PostgreSQL-roller, se [behorighetsmatris.md](behorighetsmatris.md) | employee |
| MF-08 | Historik och spårbarhet | Statusändringar med tidigare och ny status, vem som gjorde ändringen och när | application_history, employee |

## Verksamhetsregler

Reglerna nedan definierade jag själv utifrån processerna. Sju av dem skyddas direkt av databasen. Tre gäller flera tabeller och kan inte skrivas som CHECK, så de kontrolleras med SQL-frågor i `sql/04_fragor.sql`.

| Regel | Verksamhetsregel | Hur regeln stöds | Testad i |
|---|---|---|---|
| VR-01 | Lånebeloppet måste vara större än 0 | CHECK application_loan_amount_check | TC-04 |
| VR-02 | En ansökan kan bara ha någon av sju bestämda statusar | CHECK och DEFAULT 'Ny' | TC-04, Q14 |
| VR-03 | En ansökan, kreditbedömning eller ett beslut måste höra till något som finns | FOREIGN KEY | TC-03, TC-11 |
| VR-04 | En ansökan har högst en huvudsökande | Partiellt unikt index one_main_applicant | TC-07, TC-08 |
| VR-05 | Avslag och begäran om komplettering måste ha en orsak | CHECK decision_check | Transaktion 2 |
| VR-06 | Handläggare och senior handläggare måste vara olika personer | CHECK decision_check1 | TC-13, TC-14 |
| VR-07 | Ett dokument får vara högst 10 MB och PDF, JPG eller PNG | CHECK | TC-09, TC-10 |
| VR-08 | Lånebeloppet får inte vara större än objektvärdet minus kontantinsatsen | Kontrollfråga | Q05 |
| VR-09 | Lån över 5 MSEK måste godkännas av en senior handläggare | Kontrollfråga | Q13 |
| VR-10 | Skuldkvot över 6 eller betalningsanmärkning ger riskklass Hög | Kontrollfråga | Q07, BUG-01 |

