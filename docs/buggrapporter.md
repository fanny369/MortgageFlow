# Buggrapporter

Fel och avvikelser som jag hittade under testningen.

| ID | Titel | Allvarlighet | Status |
|---|---|---|---|
| BUG-01 | Riskklass Låg accepteras trots skuldkvot över 6 | Medel | Öppen |
| BUG-02 | Händelser i fel ordning i testdatan | Hög | Åtgärdad |
| BUG-03 | Villkoren hade kvar ett felstavat tabellnamn | Låg | Åtgärdad |

## BUG-01 – Riskklass Låg accepteras trots skuldkvot över 6

| Fält | Innehåll |
|---|---|
| Allvarlighet | Medel |
| Krav | KRAV-14: skuldkvot över 6 eller betalningsanmärkning ska ge riskklass Hög |
| Steg för att återskapa | 1. `BEGIN;`<br>2. Lägg in en kreditbedömning med `debt_ratio = 7` och `risk_level = 'Låg'`.<br>3. Kör kontrollfrågan Q07.<br>4. `ROLLBACK;` |
| Förväntat resultat | Databasen avvisar raden |
| Faktiskt resultat | Raden sparas. Kontrollfrågan hittar den |
| Orsak | Regeln är ingen CHECK i databasen, den kontrolleras bara med en fråga |
| Status | Öppen. Regeln skyddar bara om någon kör kontrollfrågan |

## BUG-02 – Händelser i fel ordning i testdatan

| Fält | Innehåll |
|---|---|
| Allvarlighet | Hög |
| Krav | MF-08: historiken ska visa vad som hände och när |
| Steg för att återskapa | Kör `sql/09_datumkontroll.sql` på den första versionen av testdatan |
| Förväntat resultat | 0 rader i alla fem kontrollerna |
| Faktiskt resultat | Sammanlagt 16 avvikande rader. Bland annat hade ansökan 1 betalats ut den 9 september men godkänts först den 10 september |
| Orsak | Datumen i historiken räknades fram med ett fast antal dagar och jämfördes inte med besluten |
| Åtgärd | Skriptet för testdata rättades så att datumen följer beslut och kreditbedömningar |
| Status | Åtgärdad.Efter att testdatan lästs in igen ger alla kontroller 0 rader.|

## BUG-03 – Villkoren hade kvar ett felstavat tabellnamn

| Fält | Innehåll |
|---|---|
| Allvarlighet | Låg |
| Hittad i | TC-03 |
| Förväntat resultat | Felmeddelandet nämner `application_property_id_fkey` |
| Faktiskt resultat | Felmeddelandet nämner `appliacation_property_id_fkey` |
| Orsak | Tabellen skapades först som `appliacation` och döptes sedan om. Villkoren behåller sina gamla namn vid omdöpning |
| Åtgärd | Elva villkor döptes om med `ALTER TABLE ... RENAME CONSTRAINT` |
| Status | Åtgärdad |

