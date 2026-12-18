-- MortgageFlow –  Testdata
-- Endast syntetisk data. Personnummer är Skatteverkets testpersonnummer
-- (giltiga, men tilldelas aldrig verkliga personer). E-post använder domänen .test.
-- Kör delarna i ordning: DEL A → DEL B → DEL C.

-- =====================================================================
-- DEL A: Tabeller utan främmande nycklar (employee, customer, property)
-- =====================================================================

INSERT INTO mortgageflow.employee
    (employee_id, employee_number, first_name, last_name, email, role, status)
VALUES
    (1, 'H1001', 'Anna', 'Berg', 'anna.berg@nordfinance.test', 'Handläggare', 'Aktiv'),
    (2, 'H1002', 'Johan', 'Ek', 'johan.ek@nordfinance.test', 'Handläggare', 'Aktiv'),
    (3, 'H1003', 'Lars', 'Dahl', 'lars.dahl@nordfinance.test', 'Handläggare', 'Inaktiv'),
    (4, 'S2001', 'Erik', 'Lund', 'erik.lund@nordfinance.test', 'Senior handläggare', 'Aktiv'),
    (5, 'S2002', 'Maria', 'Holm', 'maria.holm@nordfinance.test', 'Senior handläggare', 'Aktiv'),
    (6, 'A3001', 'Sara', 'Nyström', 'sara.nystrom@nordfinance.test', 'Administratör', 'Aktiv'),
    (7, 'SYS0001', 'MortgageFlow', 'System', 'system@nordfinance.test', 'System', 'Aktiv');

INSERT INTO mortgageflow.customer
    (customer_id, personnummer, first_name, last_name, email, phone,
     address, postal_code, city, civil_status, status, created_date)
VALUES
    (1, '19800207-2398', 'Erik', 'Andersson', 'erik.andersson@example.test', '+46701000001', 'Provgatan 2', '412 50', 'Göteborg', 'Gift', 'Aktiv', '2026-08-03'),  -- huvudsökande med medsökande
    (2, '19820314-2388', 'Karin', 'Andersson', 'karin.andersson@example.test', '+46701000002', 'Provgatan 2', '412 50', 'Göteborg', 'Gift', 'Aktiv', '2026-08-05'),  -- medsökande till kund 1
    (3, '19850419-2397', 'Ali', 'Hassan', 'ali.hassan@example.test', '+46701000003', 'Testgatan 3', '111 22', 'Stockholm', 'Ogift', 'Aktiv', '2026-08-07'),  -- lån på 5 000 001 kr
    (4, '19900601-2380', 'Linnea', 'Svensson', 'linnea.svensson@example.test', '+46701000004', 'Exempelgränd 3', '222 21', 'Lund', 'Sambo', 'Aktiv', '2026-08-09'),
    (5, '19890705-2396', 'Oskar', 'Nilsson', 'oskar.nilsson@example.test', NULL, 'Exempelgränd 3', '222 21', 'Lund', 'Sambo', 'Aktiv', '2026-08-11'),  -- telefon saknas (valfritt fält)
    (6, '19780807-2388', 'Fatima', 'Yilmaz', 'fatima.yilmaz@example.test', '+46701000006', 'Fiktivgatan 7', '211 18', 'Malmö', 'Skild', 'Aktiv', '2026-08-13'),  -- skuldkvot 6,01, söker igen
    (7, '19520415-2192', 'Gunnar', 'Persson', 'gunnar.persson@example.test', '+4687000007', 'Exempelvägen 11', '702 10', 'Örebro', 'Änka/Änkling', 'Aktiv', '2026-08-15'),  -- pensionär, kort fast nummer
    (8, '20031024-2383', 'Sofia', 'Lindqvist', 'sofia.lindqvist@example.test', '+46701000008', 'Demogatan 12', '903 25', 'Umeå', 'Ogift', 'Aktiv', '2026-08-17'),  -- student, låg inkomst
    (9, '19750107-9292', 'Mikael', 'Johansson', 'mikael.johansson@example.test', '+46701000009', 'Sjövägen 9', '762 91', 'Rimbo', 'Gift', 'Aktiv', '2026-08-19'),  -- egenföretagare, två ansökningar
    (10, '19981227-2384', 'Elin', 'Karlsson', 'elin.karlsson@example.test', '+46701000010', 'Demogatan 12', '903 25', 'Umeå', 'Ogift', 'Aktiv', '2026-08-21'),  -- timanställd + låg inkomst
    (11, '19790130-2393', 'Jonas', 'Berglund', 'jonas.berglund@example.test', '+46701000011', 'Testvägen 14', '18230', 'Danderyd', 'Gift', 'Aktiv', '2026-08-23'),  -- postnummer utan mellanslag
    (12, '19810307-2388', 'Maja', 'Berglund', 'maja.berglund@example.test', '+46701000012', 'Testvägen 14', '18230', 'Danderyd', 'Gift', 'Aktiv', '2026-08-25'),
    (13, '19930423-2391', 'Ahmed', 'Rahimi', 'ahmed.rahimi@example.test', '+46701000013', 'Testgränd 8', '583 30', 'Linköping', 'Ogift', 'Aktiv', '2026-08-27'),  -- visstid, komplettering
    (14, '19880601-2384', 'Emma', 'Ström', 'emma.strom@example.test', '+46701000014', 'Demogatan 6', '753 20', 'Uppsala', 'Ogift', 'Aktiv', '2026-08-29'),  -- betalningsanmärkning
    (15, '19840621-2392', 'Viktor', 'Lund', 'viktor.lund@example.test', '+46701000015', 'Provvägen 14', '431 30', 'Mölndal', 'Skild', 'Aktiv', '2026-08-31'),  -- arbetslös, inkomst 0
    (16, '19950810-2382', 'Ida', 'Sjöberg', 'ida.sjoberg@example.test', '+46701000016', 'Testgatan 16', '111 30', 'Stockholm', 'Ogift', 'Inaktiv', '2026-09-02'),  -- inaktiv kund utan ansökan
    (17, '19830831-2399', 'Henrik', 'Öberg', 'henrik.oberg@example.test', '+46701000017', 'Provgatan 10', '113 50', 'Stockholm', 'Gift', 'Aktiv', '2026-09-04'),  -- skuldkvot exakt 6,00
    (18, '19841006-2387', 'Nora', 'Öberg', 'nora.oberg@example.test', '+46701000018', 'Provgatan 10', '113 50', 'Stockholm', 'Gift', 'Aktiv', '2026-09-06'),
    (19, '19871205-2391', 'Peter', 'Wallin', 'peter.wallin@example.test', '+46701000019', 'Provvägen 14', '431 30', 'Mölndal', 'Ogift', 'Aktiv', '2026-09-08'),
    (20, '19961206-2381', 'Amanda', 'Falk', 'amanda.falk@example.test', '+46701000020', 'Demogatan 6', '753 20', 'Uppsala', 'Sambo', 'Aktiv', '2026-09-10'),  -- visstid, komplettering
    (21, '19910213-2389', 'Johanna', 'Ek', 'johanna.ek@example.test', '+46701000021', 'Fiktivvägen 15', '252 20', 'Helsingborg', 'Ogift', 'Aktiv', '2026-09-12'),  -- lån på 4 999 999 kr
    (22, '19770316-2391', 'David', 'Mäkinen', 'david.makinen@example.test', '+46701000022', 'Testvägen 1', '123 45', 'Stockholm', 'Gift', 'Aktiv', '2026-09-14'),
    (23, '19940321-2385', 'Rebecka', 'Holm', 'rebecka.holm@example.test', '+46701000023', 'Testgatan 13', '118 20', 'Stockholm', 'Sambo', 'Aktiv', '2026-09-16'),  -- budgivning, samma bostad som ansökan 14
    (24, '19930605-2391', 'Simon', 'Holm', 'simon.holm@example.test', '+46701000024', 'Testgatan 13', '118 20', 'Stockholm', 'Sambo', 'Aktiv', '2026-09-18'),
    (25, '19860615-2380', 'Hanna', 'Wikström', 'hanna.wikstrom@example.test', '+46701000025', 'Radhusvägen 17', '722 15', 'Västerås', 'Ogift', 'Aktiv', '2026-09-20'),
    (26, '19900825-2398', 'Mattias', 'Sandberg', 'mattias.sandberg@example.test', '+46701000026', 'Provgatan 16', '416 64', 'Göteborg', 'Ogift', 'Aktiv', '2026-09-22');

INSERT INTO mortgageflow.property
    (property_id, property_type, address, postal_code, city, market_value)
VALUES
    (1, 'Villa', 'Testvägen 1', '123 45', 'Stockholm', 6000000),
    (2, 'Bostadsrätt', 'Provgatan 2', '412 50', 'Göteborg', 3000000),
    (3, 'Radhus', 'Exempelgränd 3', '222 21', 'Lund', 4500000),
    (4, 'Villa', 'Testvägen 14', '182 30', 'Danderyd', 7000000),
    (5, 'Villa', 'Provvägen 5', '167 51', 'Bromma', 8000000),
    (6, 'Bostadsrätt', 'Demogatan 6', '753 20', 'Uppsala', 2500000),
    (7, 'Bostadsrätt', 'Fiktivgatan 7', '211 18', 'Malmö', 2000000),
    (8, 'Radhus', 'Testgränd 8', '583 30', 'Linköping', 3500000),
    (9, 'Fritidshus', 'Sjövägen 9', '762 91', 'Rimbo', 1500000),
    (10, 'Bostadsrätt', 'Provgatan 10', '113 50', 'Stockholm', 4000000),
    (11, 'Villa', 'Exempelvägen 11', '702 10', 'Örebro', 3800000),
    (12, 'Bostadsrätt', 'Demogatan 12', '903 25', 'Umeå', 1800000),
    (13, 'Bostadsrätt', 'Testgatan 13', '118 20', 'Stockholm', 5200000),
    (14, 'Radhus', 'Provvägen 14', '431 30', 'Mölndal', 4200000),
    (15, 'Villa', 'Fiktivvägen 15', '252 20', 'Helsingborg', 6000000),
    (16, 'Bostadsrätt', 'Provgatan 16', '416 64', 'Göteborg', 2800000),
    (17, 'Radhus', 'Radhusvägen 17', '722 15', 'Västerås', 3200000);

-- =====================================================================
-- DEL B: financial_info, application, application_applicant
-- =====================================================================

INSERT INTO mortgageflow.financial_info
    (financial_info_id, customer_id, employment_type, employer,
     annual_income, monthly_expenses, other_debts, registered_date)
VALUES
    (1, 1, 'Tillsvidareanställd', 'Volvo Testbolag AB', 540000, 14000, 60000, '2026-08-03'),
    (2, 2, 'Tillsvidareanställd', 'Region Testland', 480000, 12000, 40000, '2026-08-05'),
    (3, 3, 'Tillsvidareanställd', 'Testbank Konsult AB', 1200000, 22000, 0, '2026-08-07'),
    (4, 4, 'Tillsvidareanställd', 'Lunds Testskola', 460000, 13000, 100000, '2026-08-09'),
    (5, 5, 'Tillsvidareanställd', 'Skånsk Test AB', 440000, 12000, 50000, '2026-08-11'),
    (6, 6, 'Tillsvidareanställd', 'Malmö Testhandel AB', 300000, 11000, 203000, '2026-08-13'),
    (7, 7, 'Pensionär', NULL, 400000, 10000, 0, '2026-08-15'),  -- pensionär utan arbetsgivare
    (8, 8, 'Student', NULL, 120000, 8000, 0, '2026-08-17'),  -- student
    (9, 9, 'Egenföretagare', NULL, 700000, 15000, 0, '2026-08-19'),  -- egenföretagare utan arbetsgivare
    (10, 10, 'Timanställd', 'Umeå Testcafé AB', 220000, 9000, 30000, '2026-08-21'),  -- instabil anställning + låg inkomst
    (11, 11, 'Tillsvidareanställd', 'Danderyd Test AB', 900000, 20000, 0, '2026-08-23'),
    (12, 12, 'Tillsvidareanställd', 'Stockholms Testsjukhus', 600000, 15000, 0, '2026-08-25'),
    (13, 13, 'Visstidsanställd', 'Linköpings Testlabb AB', 540000, 13000, 50000, '2026-08-27'),  -- kund 13: första uppgiften
    (14, 13, 'Visstidsanställd', 'Linköpings Testlabb AB', 580000, 13000, 50000, '2026-10-05'),  -- kund 13: ny uppgift efter komplettering
    (15, 14, 'Tillsvidareanställd', 'Uppsala Testbutik AB', 480000, 12000, 80000, '2026-08-29'),
    (16, 15, 'Arbetslös', NULL, 0, 7000, 25000, '2026-08-31'),  -- inkomst 0 (gränsvärde)
    (17, 16, 'Tillsvidareanställd', 'Testföretaget AB', 380000, 10000, 0, '2026-09-02'),
    (18, 17, 'Tillsvidareanställd', 'Stockholm Test AB', 330000, 11000, 100000, '2026-09-04'),
    (19, 18, 'Tillsvidareanställd', 'Testkommunen', 270000, 10000, 100000, '2026-09-06'),
    (20, 19, 'Tillsvidareanställd', 'Mölndal Test AB', 750000, 16000, 0, '2026-09-08'),
    (21, 20, 'Visstidsanställd', 'Uppsala Testteater', 380000, 11000, 20000, '2026-09-10'),
    (22, 21, 'Tillsvidareanställd', 'Helsingborg Test AB', 1100000, 20000, 0, '2026-09-12'),
    (23, 22, 'Tillsvidareanställd', 'Testkoncernen AB', 950000, 18000, 0, '2026-09-14'),
    (24, 23, 'Tillsvidareanställd', 'Testbyrån AB', 520000, 12000, 0, '2026-09-16'),
    (25, 24, 'Tillsvidareanställd', 'Testverkstaden AB', 500000, 12000, 0, '2026-09-18'),
    (26, 25, 'Tillsvidareanställd', 'Västerås Test AB', 650000, 14000, 0, '2026-09-20'),
    (27, 26, 'Tillsvidareanställd', 'Göteborg Test AB', 560000, 13000, 0, '2026-09-22');

INSERT INTO mortgageflow.application
    (application_id, property_id, loan_amount, down_payment, application_date, status)
VALUES
    (1, 2, 2400000, 600000, '2026-09-01', 'Utbetald'),  -- lånebelopp = objektvärde − kontantinsats (gränsvärde)
    (2, 9, 1000000, 500000, '2026-09-02', 'Utbetald'),  -- fritidshus
    (3, 3, 3600000, 900000, '2026-09-08', 'Godkänd'),  -- sambor
    (4, 4, 5000000, 2000000, '2026-09-10', 'Godkänd'),  -- exakt 5 000 000 kr: ingen senior krävs
    (5, 5, 5000001, 2999999, '2026-09-12', 'Godkänd'),  -- 5 000 001 kr: senior krävs
    (6, 8, 2800000, 700000, '2026-09-15', 'Godkänd'),  -- komplettering, sedan godkänd
    (7, 6, 2000000, 500000, '2026-09-18', 'Avslagen'),  -- betalningsanmärkning → hög risk
    (8, 7, 1600000, 400000, '2026-09-20', 'Avslagen'),  -- skuldkvot 6,01
    (9, 11, 3300000, 500000, '2026-09-22', 'Avslagen'),  -- skuldkvot 8,25, belåningsgrad 86,84 %
    (10, 10, 3400000, 600000, '2026-10-01', 'Kreditkontroll pågår'),  -- skuldkvot exakt 6,00 och belåningsgrad exakt 85 %
    (11, 14, 3000000, 1200000, '2026-10-03', 'Kreditkontroll pågår'),
    (12, 12, 1500000, 300000, '2026-10-05', 'Komplettering krävs'),  -- timanställd + låg inkomst
    (13, 6, 1800000, 500000, '2026-10-08', 'Komplettering krävs'),  -- samma bostad som ansökan 7
    (14, 13, 4000000, 1200000, '2026-10-12', 'Under granskning'),  -- budgivning: samma bostad som ansökan 17
    (15, 1, 4500000, 1500000, '2026-10-15', 'Under granskning'),
    (16, 15, 4999999, 1000001, '2026-10-18', 'Under granskning'),  -- 4 999 999 kr
    (17, 13, 3900000, 1300000, '2026-11-02', 'Ny'),  -- budgivning: samma bostad som ansökan 14
    (18, 12, 1200000, 300000, '2026-11-05', 'Ny'),  -- student med låg inkomst
    (19, 7, 1400000, 600000, '2026-11-10', 'Ny'),  -- kund 6 söker igen efter avslag
    (20, 17, 2700000, 500000, '2026-11-15', 'Ny'),
    (21, 14, 2500000, 400000, '2026-11-20', 'Ny'),  -- arbetslös, inkomst 0
    (22, 16, 2000000, 800000, '2026-11-25', 'Ny');

INSERT INTO mortgageflow.application_applicant
    (application_id, customer_id, applicant_role)
VALUES
    (1, 1, 'Huvudsökande'),
    (1, 2, 'Medsökande'),
    (2, 9, 'Huvudsökande'),
    (3, 4, 'Huvudsökande'),
    (3, 5, 'Medsökande'),
    (4, 11, 'Huvudsökande'),
    (4, 12, 'Medsökande'),
    (5, 3, 'Huvudsökande'),
    (6, 13, 'Huvudsökande'),
    (7, 14, 'Huvudsökande'),
    (8, 6, 'Huvudsökande'),
    (9, 7, 'Huvudsökande'),
    (10, 17, 'Huvudsökande'),
    (10, 18, 'Medsökande'),
    (11, 19, 'Huvudsökande'),
    (12, 10, 'Huvudsökande'),
    (13, 20, 'Huvudsökande'),
    (14, 9, 'Huvudsökande'),
    (15, 22, 'Huvudsökande'),
    (16, 21, 'Huvudsökande'),
    (17, 23, 'Huvudsökande'),
    (17, 24, 'Medsökande'),
    (18, 8, 'Huvudsökande'),
    (19, 6, 'Huvudsökande'),
    (20, 25, 'Huvudsökande'),
    (21, 15, 'Huvudsökande'),
    (22, 26, 'Huvudsökande');

-- =====================================================================
-- DEL C: credit_assessment, decision, application_history, document
-- =====================================================================

-- Riskregel (antagande): Hög om skuldkvot > 6 eller betalningsanmärkning > 0,
-- Medel om skuldkvot > 4,5 eller belåningsgrad > 85 %, annars Låg.
INSERT INTO mortgageflow.credit_assessment
    (credit_assessment_id, application_id, credit_score, payment_remarks, debt_balance,
     taxed_income, debt_ratio, loan_to_value, risk_level, assessment_date)
VALUES
    (1, 1, 860, 0, 100000, 1020000, 2.45, 80.00, 'Låg', '2026-09-06'),
    (2, 2, 820, 0, 0, 700000, 1.43, 66.67, 'Låg', '2026-09-07'),
    (3, 3, 790, 0, 150000, 900000, 4.17, 80.00, 'Låg', '2026-09-13'),
    (4, 4, 880, 0, 0, 1500000, 3.33, 71.43, 'Låg', '2026-09-15'),
    (5, 5, 900, 0, 0, 1200000, 4.17, 62.50, 'Låg', '2026-09-17'),
    (6, 6, 700, 0, 50000, 580000, 4.91, 80.00, 'Medel', '2026-10-07'),
    (7, 7, 420, 2, 80000, 480000, 4.33, 80.00, 'Hög', '2026-09-23'),
    (8, 8, 610, 0, 203000, 300000, 6.01, 80.00, 'Hög', '2026-09-25'),
    (9, 9, 650, 0, 0, 400000, 8.25, 86.84, 'Hög', '2026-09-27'),
    (10, 10, 740, 0, 200000, 600000, 6.00, 85.00, 'Medel', '2026-10-06');

INSERT INTO mortgageflow.decision
    (decision_id, application_id, decision, decision_date,
     case_officer_id, senior_case_officer_id, reason)
VALUES
    (1, 1, 'Godkänd', '2026-09-10', 1, NULL, NULL),
    (2, 2, 'Godkänd', '2026-09-11', 3, NULL, NULL),  -- fattat av H1003 som senare blev inaktiv
    (3, 3, 'Godkänd', '2026-09-16', 1, NULL, NULL),
    (4, 4, 'Godkänd', '2026-09-18', 2, NULL, NULL),  -- exakt 5 MSEK utan senior
    (5, 5, 'Godkänd', '2026-09-20', 1, 4, NULL),  -- över 5 MSEK med senior
    (6, 6, 'Komplettering krävs', '2026-09-25', 2, NULL, 'Anställningsintyg saknas'),
    (7, 6, 'Godkänd', '2026-10-09', 2, NULL, NULL),
    (8, 7, 'Avslagen', '2026-09-26', 1, 5, 'Aktiv betalningsanmärkning'),  -- hög risk, senior inblandad
    (9, 8, 'Avslagen', '2026-09-28', 2, NULL, 'Skuldkvot 6,01 är över gränsen 6'),
    (10, 9, 'Avslagen', '2026-09-30', 1, NULL, 'Skuldkvot 8,25 är över gränsen 6'),
    (11, 12, 'Komplettering krävs', '2026-10-10', 1, NULL, 'Anställningsintyg och lönespecifikationer saknas'),
    (12, 13, 'Komplettering krävs', '2026-10-14', 2, NULL, 'Lönespecifikationer för tre månader saknas');

INSERT INTO mortgageflow.application_history
    (application_id, old_status, new_status, changed_by_id, changed_at)
VALUES
    (1, NULL, 'Ny', 7, '2026-09-01 09:15:00'),
    (1, 'Ny', 'Under granskning', 1, '2026-09-03 10:15:00'),
    (1, 'Under granskning', 'Kreditkontroll pågår', 7, '2026-09-05 08:15:00'),
    (1, 'Kreditkontroll pågår', 'Godkänd', 1, '2026-09-10 14:15:00'),
    (1, 'Godkänd', 'Utbetald', 7, '2026-09-15 13:15:00'),
    (2, NULL, 'Ny', 7, '2026-09-02 09:15:00'),
    (2, 'Ny', 'Under granskning', 3, '2026-09-04 10:15:00'),
    (2, 'Under granskning', 'Kreditkontroll pågår', 7, '2026-09-06 08:15:00'),
    (2, 'Kreditkontroll pågår', 'Godkänd', 3, '2026-09-11 14:15:00'),
    (2, 'Godkänd', 'Utbetald', 7, '2026-09-16 13:15:00'),
    (3, NULL, 'Ny', 7, '2026-09-08 09:15:00'),
    (3, 'Ny', 'Under granskning', 1, '2026-09-10 10:15:00'),
    (3, 'Under granskning', 'Kreditkontroll pågår', 7, '2026-09-12 08:15:00'),
    (3, 'Kreditkontroll pågår', 'Godkänd', 1, '2026-09-16 14:15:00'),
    (4, NULL, 'Ny', 7, '2026-09-10 09:15:00'),
    (4, 'Ny', 'Under granskning', 2, '2026-09-12 10:15:00'),
    (4, 'Under granskning', 'Kreditkontroll pågår', 7, '2026-09-14 08:15:00'),
    (4, 'Kreditkontroll pågår', 'Godkänd', 2, '2026-09-18 14:15:00'),
    (5, NULL, 'Ny', 7, '2026-09-12 09:15:00'),
    (5, 'Ny', 'Under granskning', 1, '2026-09-14 10:15:00'),
    (5, 'Under granskning', 'Kreditkontroll pågår', 7, '2026-09-16 08:15:00'),
    (5, 'Kreditkontroll pågår', 'Godkänd', 4, '2026-09-20 14:15:00'),
    (6, NULL, 'Ny', 7, '2026-09-15 09:15:00'),
    (6, 'Ny', 'Under granskning', 2, '2026-09-17 10:15:00'),
    (6, 'Under granskning', 'Komplettering krävs', 2, '2026-09-25 11:15:00'),
    (6, 'Komplettering krävs', 'Kreditkontroll pågår', 7, '2026-10-06 08:15:00'),
    (6, 'Kreditkontroll pågår', 'Godkänd', 2, '2026-10-09 14:15:00'),
    (7, NULL, 'Ny', 7, '2026-09-18 09:15:00'),
    (7, 'Ny', 'Under granskning', 1, '2026-09-20 10:15:00'),
    (7, 'Under granskning', 'Kreditkontroll pågår', 7, '2026-09-22 08:15:00'),
    (7, 'Kreditkontroll pågår', 'Avslagen', 5, '2026-09-26 14:15:00'),
    (8, NULL, 'Ny', 7, '2026-09-20 09:15:00'),
    (8, 'Ny', 'Under granskning', 2, '2026-09-22 10:15:00'),
    (8, 'Under granskning', 'Kreditkontroll pågår', 7, '2026-09-24 08:15:00'),
    (8, 'Kreditkontroll pågår', 'Avslagen', 2, '2026-09-28 14:15:00'),
    (9, NULL, 'Ny', 7, '2026-09-22 09:15:00'),
    (9, 'Ny', 'Under granskning', 1, '2026-09-24 10:15:00'),
    (9, 'Under granskning', 'Kreditkontroll pågår', 7, '2026-09-26 08:15:00'),
    (9, 'Kreditkontroll pågår', 'Avslagen', 1, '2026-09-30 14:15:00'),
    (10, NULL, 'Ny', 7, '2026-10-01 09:15:00'),
    (10, 'Ny', 'Under granskning', 2, '2026-10-03 10:15:00'),
    (10, 'Under granskning', 'Kreditkontroll pågår', 7, '2026-10-05 08:15:00'),
    (11, NULL, 'Ny', 7, '2026-10-03 09:15:00'),
    (11, 'Ny', 'Under granskning', 1, '2026-10-05 10:15:00'),
    (11, 'Under granskning', 'Kreditkontroll pågår', 7, '2026-10-07 08:15:00'),
    (12, NULL, 'Ny', 7, '2026-10-05 09:15:00'),
    (12, 'Ny', 'Under granskning', 1, '2026-10-07 10:15:00'),
    (12, 'Under granskning', 'Komplettering krävs', 1, '2026-10-10 11:15:00'),
    (13, NULL, 'Ny', 7, '2026-10-08 09:15:00'),
    (13, 'Ny', 'Under granskning', 2, '2026-10-10 10:15:00'),
    (13, 'Under granskning', 'Komplettering krävs', 2, '2026-10-14 11:15:00'),
    (14, NULL, 'Ny', 7, '2026-10-12 09:15:00'),
    (14, 'Ny', 'Under granskning', 2, '2026-10-14 10:15:00'),
    (15, NULL, 'Ny', 7, '2026-10-15 09:15:00'),
    (15, 'Ny', 'Under granskning', 1, '2026-10-17 10:15:00'),
    (16, NULL, 'Ny', 7, '2026-10-18 09:15:00'),
    (16, 'Ny', 'Under granskning', 2, '2026-10-20 10:15:00'),
    (17, NULL, 'Ny', 7, '2026-11-02 09:15:00'),
    (18, NULL, 'Ny', 7, '2026-11-05 09:15:00'),
    (19, NULL, 'Ny', 7, '2026-11-10 09:15:00'),
    (20, NULL, 'Ny', 7, '2026-11-15 09:15:00'),
    (21, NULL, 'Ny', 7, '2026-11-20 09:15:00'),
    (22, NULL, 'Ny', 7, '2026-11-25 09:15:00');

INSERT INTO mortgageflow.document
    (document_id, application_id, document_type, file_name, file_format, file_size_bytes,
     version, virus_scan_status, uploaded_by_customer_id, uploaded_by_employee_id, uploaded_at)
VALUES
    (1, 1, 'Köpekontrakt', 'kopekontrakt_app1.pdf', 'PDF', 524288, 1, 'Ren', 1, NULL, '2026-09-02 10:15:00'),  -- kunden laddar upp själv
    (2, 6, 'Anställningsintyg', 'anstallningsintyg_app6.pdf', 'PDF', 10485760, 1, 'Ren', 13, NULL, '2026-09-27 14:00:00'),  -- exakt 10 MB (gränsvärde)
    (3, 6, 'Anställningsintyg', 'anstallningsintyg_app6.pdf', 'PDF', 2097152, 2, 'Ren', NULL, 2, '2026-10-02 09:30:00'),  -- version 2 av samma fil, uppladdad av handläggare
    (4, 12, 'Lönespecifikation', 'lonespec_app12.jpg', 'JPG', 1572864, 1, 'Infekterad', 10, NULL, '2026-10-11 16:45:00'),  -- virusskanningen hittade skadlig kod
    (5, 13, 'Lönespecifikation', 'lonespec_app13.png', 'PNG', 1048576, 1, 'Ej skannad', 20, NULL, '2026-10-15 08:20:00'),  -- ännu inte skannad
    (6, 5, 'Värdering', 'vardering_app5.pdf', 'PDF', 3145728, 1, 'Ren', NULL, 1, '2026-09-13 11:00:00'),
    (7, 4, 'Köpekontrakt', 'kopekontrakt_app4.pdf', 'PDF', 819200, 1, 'Ren', 11, NULL, '2026-09-11 13:10:00'),  -- huvudsökande laddar upp
    (8, 7, 'Övrigt', 'ovrigt_app7.png', 'PNG', 1, 1, 'Ren', NULL, 5, '2026-09-24 15:05:00');  -- 1 byte (minsta tillåtna storlek)

