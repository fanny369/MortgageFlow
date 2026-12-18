-- MortgageFlow –  SQL-frågor
-- Varje fråga har ett syfte och ett förväntat resultat (mot testdatan i testdata.sql).
-- Frågor som ändrar data körs i en transaktion med ROLLBACK, så att testdatan inte ändras.

SET search_path = mortgageflow;

-- =====================================================================
-- SELECT med WHERE
-- =====================================================================

-- Q01 Aktiva kunder
-- Verifierar: att inaktiva kunder kan filtreras bort.
-- Förväntat: 25 rader (alla utom kund 16, Ida Sjöberg).
SELECT customer_id, first_name, last_name, status
FROM customer
WHERE status = 'Aktiv';

-- Q02 Lån över 5 miljoner kronor
-- Verifierar: gränsen för dubbelgodkännande. 5 000 000 kr ska INTE komma med, 5 000 001 kr ska komma med.
-- Förväntat: 1 rad, ansökan 5 (5 000 001 kr).
SELECT application_id, loan_amount, status
FROM application
WHERE loan_amount > 5000000;

-- Q03 Kreditbedömningar med hög risk
-- Verifierar: vilka ansökningar som har riskklass Hög.
-- Förväntat: 3 rader, ansökan 7 (betalningsanmärkning), 8 (skuldkvot 6,01) och 9 (skuldkvot 8,25).
SELECT application_id, debt_ratio, payment_remarks, risk_level
FROM credit_assessment
WHERE risk_level = 'Hög';

-- Q04 Dokument som inte är godkända av virusskanningen
-- Verifierar: att infekterade och oskannade filer kan hittas innan de används.
-- Förväntat: 2 rader, document 4 (Infekterad) och 5 (Ej skannad).
SELECT document_id, application_id, file_name, virus_scan_status
FROM document
WHERE virus_scan_status <> 'Ren';

-- Q05 Ansökningar där lånebeloppet är större än objektvärde minus kontantinsats (VR-08)
-- Verifierar: affärsregeln, som inte kan skrivas som CHECK eftersom värdet finns i en annan tabell.
-- Förväntat: 0 rader. Ansökan 1 ligger exakt på gränsen och ska inte komma med.
SELECT a.application_id, a.loan_amount, p.market_value, a.down_payment
FROM application AS a
INNER JOIN property AS p ON p.property_id = a.property_id
WHERE a.loan_amount > p.market_value - a.down_payment;

-- =====================================================================
-- ORDER BY
-- =====================================================================

-- Q06 De fem största lånen
-- Verifierar: sortering på belopp, störst först.
-- Förväntat: ansökan 5 (5 000 001), 4 (5 000 000), 16 (4 999 999), 15 (4 500 000), 14 (4 000 000).
SELECT application_id, loan_amount, status
FROM application
ORDER BY loan_amount DESC
LIMIT 5;

-- Q07 Kreditbedömningar sorterade efter skuldkvot
-- Verifierar: att de högsta skuldkvoterna har riskklass Hög, och var gränsen 6 går.
-- Förväntat: 10 rader. Överst 8,25 (Hög), 6,01 (Hög), 6,00 (Medel).
SELECT application_id, debt_ratio, loan_to_value, risk_level
FROM credit_assessment
ORDER BY debt_ratio DESC;

-- =====================================================================
-- INNER JOIN
-- =====================================================================

-- Q08 Beslut med handläggarens namn och roll
-- Verifierar: att varje beslut kan spåras till en anställd (MF-06, MF-08).
-- Förväntat: 12 rader, alla med rollen Handläggare.
SELECT d.decision_id, d.application_id, d.decision, e.employee_number, e.first_name, e.role
FROM decision AS d
INNER JOIN employee AS e ON e.employee_id = d.case_officer_id
ORDER BY d.decision_id;

-- Q09 Lagrad belåningsgrad jämförd med beräknad belåningsgrad
-- Verifierar: att loan_to_value stämmer med lånebelopp / objektvärde x 100.
-- Förväntat: 0 rader (ingen skillnad större än 0,01).
SELECT c.application_id, c.loan_to_value,
       ROUND(a.loan_amount / p.market_value * 100, 2) AS beraknad
FROM credit_assessment AS c
INNER JOIN application AS a ON a.application_id = c.application_id
INNER JOIN property AS p ON p.property_id = a.property_id
WHERE ABS(c.loan_to_value - ROUND(a.loan_amount / p.market_value * 100, 2)) > 0.01;

-- =====================================================================
-- LEFT JOIN
-- =====================================================================

-- Q10 Ansökningar som saknar kreditbedömning
-- Verifierar: vilka ärenden som ännu inte har gått igenom kreditkontrollen.
-- Förväntat: 12 rader (ansökan 11–22). Ansökan 11 har status Kreditkontroll pågår.
SELECT a.application_id, a.status
FROM application AS a
LEFT JOIN credit_assessment AS c ON c.application_id = a.application_id
WHERE c.credit_assessment_id IS NULL
ORDER BY a.application_id;

-- Q11 Kunder som inte är kopplade till någon ansökan
-- Verifierar: kunder utan ärende, t.ex. inför gallring (GDPR).
-- Förväntat: 1 rad, kund 16 (Inaktiv).
SELECT c.customer_id, c.first_name, c.last_name, c.status
FROM customer AS c
LEFT JOIN application_applicant AS aa ON aa.customer_id = c.customer_id
WHERE aa.application_id IS NULL;

-- =====================================================================
-- JOIN mellan minst tre tabeller
-- =====================================================================

-- Q12 Sökande, roll och bostad för varje ansökan
-- Verifierar: kopplingen kund → ansökan → bostad, inklusive medsökande.
-- Förväntat: 27 rader. Ansökan 14 och 17 har samma adress (Testgatan 13), olika sökande.
SELECT a.application_id, aa.applicant_role, c.first_name, c.last_name,
       p.address, p.city, a.loan_amount
FROM application AS a
INNER JOIN application_applicant AS aa ON aa.application_id = a.application_id
INNER JOIN customer AS c ON c.customer_id = aa.customer_id
INNER JOIN property AS p ON p.property_id = a.property_id
ORDER BY a.application_id, aa.applicant_role;

-- Q13 Lån över 5 miljoner som godkänts utan senior handläggare (VR-09)
-- Verifierar: dubbelgodkännande. Kontrollerar också att den andra personen verkligen har rollen Senior.
-- Förväntat: 0 rader.
SELECT a.application_id, a.loan_amount, d.decision, e.employee_number, e.role
FROM application AS a
INNER JOIN decision AS d ON d.application_id = a.application_id
LEFT JOIN employee AS e ON e.employee_id = d.senior_case_officer_id
WHERE a.loan_amount > 5000000
  AND d.decision = 'Godkänd'
  AND (e.employee_id IS NULL OR e.role <> 'Senior handläggare');

-- =====================================================================
-- GROUP BY och aggregatfunktioner
-- =====================================================================

-- Q14 Antal ansökningar per status
-- Verifierar: att alla sju statusar finns i testdatan.
-- Förväntat: 7 rader. Ny 6, Godkänd 4, Under granskning 3, Avslagen 3,
--            Komplettering krävs 2, Kreditkontroll pågår 2, Utbetald 2.
SELECT status, COUNT(*) AS antal
FROM application
GROUP BY status
ORDER BY antal DESC, status;

-- Q15 Lånebelopp per riskklass
-- Verifierar: summering och medelvärde per riskklass.
-- Förväntat: Låg 5 st (summa 17 000 001, medel 3 400 000), Hög 3 st (6 900 000 / 2 300 000),
--            Medel 2 st (6 200 000 / 3 100 000).
SELECT c.risk_level,
       COUNT(*)                 AS antal,
       SUM(a.loan_amount)       AS summa,
       ROUND(AVG(a.loan_amount)) AS medel
FROM credit_assessment AS c
INNER JOIN application AS a ON a.application_id = c.application_id
GROUP BY c.risk_level
ORDER BY antal DESC;

-- Q16 Minsta och största värden
-- Verifierar: att testdatan täcker gränsvärdena.
-- Förväntat: minsta lån 1 000 000, största 5 000 001, största fil 10 485 760 byte, minsta fil 1 byte.
SELECT (SELECT MIN(loan_amount) FROM application)        AS minsta_lan,
       (SELECT MAX(loan_amount) FROM application)        AS storsta_lan,
       (SELECT MAX(file_size_bytes) FROM document)       AS storsta_fil,
       (SELECT MIN(file_size_bytes) FROM document)       AS minsta_fil;

-- =====================================================================
-- INSERT
-- =====================================================================

-- Q17 Ny kund och ny ansökan
-- Verifierar: att en giltig ansökan kan registreras, och att status får standardvärdet Ny.
-- Förväntat: INSERT 0 1 två gånger, och SELECT visar status Ny. Ändringen rullas tillbaka.
BEGIN;
INSERT INTO customer (customer_id, personnummer, first_name, last_name, email,
                      address, postal_code, city, civil_status)
VALUES (27, '19920101-2393', 'Test', 'Testsson', 'test.testsson@example.test',
        'Testvägen 27', '123 45', 'Stockholm', 'Ogift');
INSERT INTO application (application_id, property_id, loan_amount, down_payment)
VALUES (23, 16, 2000000, 500000);
SELECT application_id, status, application_date FROM application WHERE application_id = 23;
ROLLBACK;

-- Q18 Ny rad i historiken
-- Verifierar: att history_id, db_user och changed_at fylls i automatiskt.
-- Förväntat: history_id 64 första gången (därefter högre: en sekvens rullas inte tillbaka),
--            db_user = inloggad användare, changed_at = nu. Raden rullas tillbaka.
BEGIN;
INSERT INTO application_history (application_id, old_status, new_status, changed_by_id)
VALUES (17, 'Ny', 'Under granskning', 1);
SELECT history_id, application_id, new_status, changed_by_id, db_user, changed_at
FROM application_history
WHERE application_id = 17
ORDER BY history_id DESC
LIMIT 1;
ROLLBACK;

-- =====================================================================
-- UPDATE
-- =====================================================================

-- Q19 Avaktivera en anställd
-- Verifierar: att en anställd kan avaktiveras utan att tidigare beslut försvinner.
-- Förväntat: UPDATE 1. Johans beslut finns kvar (5 st). Rullas tillbaka.
BEGIN;
UPDATE employee SET status = 'Inaktiv' WHERE employee_number = 'H1002';
SELECT COUNT(*) AS johans_beslut
FROM decision AS d
INNER JOIN employee AS e ON e.employee_id = d.case_officer_id
WHERE e.employee_number = 'H1002';
ROLLBACK;

-- Q20 Ny version av ett dokument efter virusskanning
-- Verifierar: att virusskanningens status kan uppdateras.
-- Förväntat: UPDATE 1, document 5 får status Ren. Rullas tillbaka.
BEGIN;
UPDATE document SET virus_scan_status = 'Ren' WHERE document_id = 5;
SELECT document_id, virus_scan_status FROM document WHERE document_id = 5;
ROLLBACK;

-- =====================================================================
-- DELETE
-- =====================================================================

-- Q21 Ta bort en infekterad fil
-- Verifierar: att en fil utan beroenden kan tas bort.
-- Förväntat: DELETE 1, och 7 dokument finns kvar. Rullas tillbaka.
BEGIN;
DELETE FROM document WHERE virus_scan_status = 'Infekterad';
SELECT COUNT(*) AS antal_dokument FROM document;
ROLLBACK;

-- Q22 Ta bort en kund utan ansökan (gallring)
-- Verifierar: att en inaktiv kund utan ärende kan raderas, och i vilken ordning.
-- Kunden har en rad i financial_info. ON DELETE RESTRICT stoppar därför en direkt
-- radering av kunden, så financial_info måste tas bort först.
-- Förväntat: DELETE 1 (financial_info) och DELETE 1 (kund 16). Rullas tillbaka.
BEGIN;
DELETE FROM financial_info WHERE customer_id = 16;
DELETE FROM customer
WHERE customer_id = 16
  AND status = 'Inaktiv'
  AND customer_id NOT IN (SELECT customer_id FROM application_applicant);
ROLLBACK;

