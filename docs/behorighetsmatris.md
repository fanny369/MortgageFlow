# Behörighetsmatris

Matrisen togs fram innan rollerna skapades. Den visar vilka operationer varje roll får göra och på vilka tabeller.

## Databas- och schemanivå

| Operation | mf_handlaggare | mf_senior | mf_utvecklare | mf_testare |
|---|---|---|---|---|
| CONNECT (databasen) | Ja | Ja | Ja | Ja |
| USAGE (schemat) | Ja | Ja | Ja | Ja |
| CREATE (nya objekt i schemat) | Nej | Nej | Ja | Nej |
| ALTER befintliga tabeller | Nej | Nej | Nej | Nej |
| DROP befintliga tabeller | Nej | Nej | Nej | Nej |
| ALTER och DROP av egna nya objekt | – | – | Ja (som ägare) | – |

Alla som inte uttryckligen har fått CONNECT stängs ute med REVOKE CONNECT ... FROM PUBLIC. Ändringar i befintliga tabeller får bara ägaren göra, via versionshanterade skript.

## Operationer per roll

| Operation | mf_handlaggare | mf_senior | mf_utvecklare | mf_testare |
|---|---|---|---|---|
| SELECT | Alla tabeller | Alla tabeller | Alla utom financial_info. I customer bara kund-ID, ort, civilstånd, status och datum | Alla tabeller |
| INSERT | customer, financial_info, property, application, application_applicant, decision, application_history, document | Som handläggare | Inga | Alla tabeller |
| UPDATE | customer, financial_info, property, application, application_applicant | Som handläggare + decision | Inga | Alla tabeller |
| DELETE | Inga | Inga | Inga | Alla tabeller |

## Tabellnivå

S = SELECT, s = SELECT på vissa kolumner, I = INSERT, U = UPDATE, D = DELETE, – = ingen åtkomst

| Tabell | mf_handlaggare | mf_senior | mf_utvecklare | mf_testare |
|---|---|---|---|---|
| customer | S I U | S I U | s | S I U D |
| financial_info | S I U | S I U | – | S I U D |
| property | S I U | S I U | S | S I U D |
| application | S I U | S I U | S | S I U D |
| application_applicant | S I U | S I U | S | S I U D |
| credit_assessment | S | S | S | S I U D |
| employee | S | S | S | S I U D |
| decision | S I | S I U | S | S I U D |
| application_history | S I | S I | S | S I U D |
| document | S I | S I | S | S I U D |

Ingen roll utom testaren får radera data. Historik och beslut kan bara läggas till, inte ändras, utom att en senior handläggare kan ändra ett beslut. Kreditbedömningen skapas av systemet och kan bara läsas.

## Användare

| Användare | Roll |
|---|---|
| anna_berg | mf_handlaggare |
| lars_dahl | mf_handlaggare |
| erik_lund | mf_senior |
| alex_utvecklare | mf_utvecklare |
| kim_testare | mf_testare |

Rollerna skapas i `sql/07_roller.sql`.

