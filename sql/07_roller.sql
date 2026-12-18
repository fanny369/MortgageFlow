-- MortgageFlow –  Roller, behörigheter och användare
-- Kör som postgres, ansluten till mortgageflow_test.
-- Lösenorden är platshållare: byt dem innan skriptet körs och lägg aldrig
-- riktiga lösenord i Git eller i inlämningen.

-- =====================================================================
-- Steg 1: Stäng databasen för alla som inte uttryckligen får ansluta
-- =====================================================================
REVOKE CONNECT ON DATABASE mortgageflow_test FROM PUBLIC;

-- =====================================================================
-- Steg 2: Fyra roller (NOLOGIN) – en per arbetsuppgift
-- =====================================================================
CREATE ROLE mf_handlaggare NOLOGIN;   -- Banken: bolånehandläggare
CREATE ROLE mf_senior      NOLOGIN;   -- Banken: senior handläggare
CREATE ROLE mf_utvecklare  NOLOGIN;   -- Utvecklingsteamet
CREATE ROLE mf_testare     NOLOGIN;   -- Testorganisationen

GRANT CONNECT ON DATABASE mortgageflow_test
    TO mf_handlaggare, mf_senior, mf_utvecklare, mf_testare;
GRANT USAGE ON SCHEMA mortgageflow
    TO mf_handlaggare, mf_senior, mf_utvecklare, mf_testare;

-- =====================================================================
-- Steg 3: Behörigheter per roll
-- =====================================================================

-- Handläggare: läser hela ärendet, registrerar och ändrar, men raderar inget
GRANT SELECT ON ALL TABLES IN SCHEMA mortgageflow TO mf_handlaggare;
GRANT INSERT, UPDATE ON mortgageflow.customer, mortgageflow.financial_info,
                        mortgageflow.property, mortgageflow.application,
                        mortgageflow.application_applicant
    TO mf_handlaggare;
GRANT INSERT ON mortgageflow.decision, mortgageflow.application_history,
                mortgageflow.document
    TO mf_handlaggare;

-- Senior handläggare: allt som handläggaren får, och kan dessutom ändra beslut
GRANT mf_handlaggare TO mf_senior;
GRANT UPDATE ON mortgageflow.decision TO mf_senior;

-- Utvecklare: får skapa nya objekt i schemat och läsa data, men inte ändra data.
-- Ser inte vem kunden är eller kundens ekonomi.
GRANT CREATE ON SCHEMA mortgageflow TO mf_utvecklare;
GRANT SELECT ON mortgageflow.property, mortgageflow.application,
                mortgageflow.application_applicant, mortgageflow.credit_assessment,
                mortgageflow.decision, mortgageflow.application_history,
                mortgageflow.document, mortgageflow.employee
    TO mf_utvecklare;
GRANT SELECT (customer_id, city, civil_status, status, created_date)
    ON mortgageflow.customer TO mf_utvecklare;

-- Testare: läser in, ändrar och rensar testdata. Får inte ändra tabellstrukturen.
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA mortgageflow TO mf_testare;

-- =====================================================================
-- Steg 4: Användare (LOGIN) – personer som får en roll
-- =====================================================================
CREATE ROLE anna_berg       LOGIN PASSWORD 'BYT_TILL_EGET_LOSENORD_1' IN ROLE mf_handlaggare;
CREATE ROLE lars_dahl       LOGIN PASSWORD 'BYT_TILL_EGET_LOSENORD_2' IN ROLE mf_handlaggare;
CREATE ROLE erik_lund       LOGIN PASSWORD 'BYT_TILL_EGET_LOSENORD_3' IN ROLE mf_senior;
CREATE ROLE alex_utvecklare LOGIN PASSWORD 'BYT_TILL_EGET_LOSENORD_4' IN ROLE mf_utvecklare;
CREATE ROLE kim_testare     LOGIN PASSWORD 'BYT_TILL_EGET_LOSENORD_5' IN ROLE mf_testare;
i
