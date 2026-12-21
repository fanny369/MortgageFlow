# Krav
# Krav

Processerna MF-01 till MF-08 kommer från uppgiftsbeskrivningen i kursen. Utifrån dem skrev jag krav som går att testa. Varje krav har ett ID (KRAV-01, KRAV-02 …) och visar vilket test som verifierar det. Kolumnen Källa visar vilken process kravet kommer från. Testfallen finns i [testfall.md](testfall.md).

## Verksamhetsprocesser

| ID | Process | Tabeller |
|---|---|---|
| MF-01 | Kundregistrering | customer |
| MF-02 | Bolåneansökan | application, application_applicant, document |
| MF-03 | Ekonomiska uppgifter | financial_info |
| MF-04 | Bostadsinformation | property |
| MF-05 | Kreditbedömning | credit_assessment |
| MF-06 | Beslut | decision, employee |
| MF-07 | Åtkomsthantering | employee, PostgreSQL-roller |
| MF-08 | Historik och spårbarhet | application_history |

## Krav som verifieras med testfall

| Krav-ID | Krav | Prioritet | Källa | Verifieras med |
|---|---|---|---|---|
| KRAV-01 | Systemet ska ge varje kund ett unikt kund-ID. | Hög | MF-01 | TC-01, TC-02 |
| KRAV-02 | Systemet ska ge en ny kund status Aktiv om ingen status anges. | Medel | MF-01 | TC-02 |
| KRAV-03 | Systemet ska bara tillåta ansökningar för en bostad som finns registrerad. | Hög | MF-02, MF-04 | TC-03, TC-04 |
| KRAV-04 | Systemet ska ge en ny ansökan status Ny om ingen status anges. | Medel | MF-02 | TC-04 |
| KRAV-05 | Systemet ska kräva en e-postadress för varje kund. | Hög | MF-01 | TC-05 |
| KRAV-06 | Systemet ska tillåta att en kund saknar telefonnummer. | Medel | MF-01, GDPR (uppgiftsminimering) | TC-06 |
| KRAV-07 | Systemet ska tillåta högst en huvudsökande per ansökan. | Hög | MF-02 | TC-07 |
| KRAV-08 | Systemet ska tillåta medsökande på en ansökan. | Medel | MF-02 | TC-08 |
| KRAV-09 | Systemet ska avvisa dokument som är större än 10 MB (10 485 760 byte). | Hög | MF-02 | TC-09, TC-10 |
| KRAV-10 | Systemet ska inte tillåta att en ansökan tas bort när den har kopplade uppgifter. | Hög | MF-08 | TC-11 |
| KRAV-11 | Systemet ska tillåta att en kund utan ärenden tas bort. | Medel | MF-01, GDPR (gallring) | TC-12 |
| KRAV-12 | Systemet ska kräva att handläggare och senior handläggare är olika personer. | Hög | MF-06 | TC-13, TC-14 |

## Krav som verifieras på annat sätt

Kraven nedan gäller flera tabeller eller ett helt flöde. De testas med SQL-frågor eller transaktioner i stället för testfall.

| Krav-ID | Krav | Prioritet | Källa | Verifieras med |
|---|---|---|---|---|
| KRAV-13 | Lånebeloppet får inte vara större än bostadens värde minus kontantinsatsen. | Hög | MF-02, MF-04 | Q05 |
| KRAV-14 | En kreditbedömning med skuldkvot över 6 eller betalningsanmärkning ska ha riskklass Hög. | Hög | MF-05 | Q07, BUG-01 |
| KRAV-15 | Systemet ska kräva en orsak vid avslag och begäran om komplettering. | Hög | MF-06 | Transaktion 2 |
| KRAV-16 | Ett lån över 5 MSEK ska godkännas av en senior handläggare. | Hög | MF-06 | Q13 |

