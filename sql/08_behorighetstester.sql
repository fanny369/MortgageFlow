-- MortgageFlow – Behörighetstester och förändringar
-- Varje avsnitt anger i vilken anslutning i pgAdmin det ska köras.
-- Kör i ordning. Scenarierna i Del C ändrar behörigheterna permanent.

-- #####################################################################
-- DEL A – Kör som postgres: kontroll av behörighetsmatrisen
-- #####################################################################

-- A1 Databas- och schemanivå
SELECT r.rolname AS roll,
       has_database_privilege(r.rolname, 'mortgageflow_test', 'CONNECT') AS connect,
       has_schema_privilege(r.rolname, 'mortgageflow', 'USAGE')         AS usage,
       has_schema_privilege(r.rolname, 'mortgageflow', 'CREATE')        AS skapa
FROM (VALUES ('mf_handlaggare'), ('mf_senior'), ('mf_utvecklare'), ('mf_testare')) AS r(rolname);

-- A2 Tabellnivå: S = SELECT, s = SELECT på vissa kolumner, I = INSERT, U = UPDATE, D = DELETE
SELECT t.tablename AS tabell,
       r.rolname   AS roll,
       CASE WHEN has_table_privilege(r.rolname, 'mortgageflow.' || t.tablename, 'SELECT') THEN 'S'
            WHEN has_any_column_privilege(r.rolname, 'mortgageflow.' || t.tablename, 'SELECT') THEN 's'
            ELSE '-' END
    || CASE WHEN has_table_privilege(r.rolname, 'mortgageflow.' || t.tablename, 'INSERT') THEN 'I' ELSE '-' END
    || CASE WHEN has_table_privilege(r.rolname, 'mortgageflow.' || t.tablename, 'UPDATE') THEN 'U' ELSE '-' END
    || CASE WHEN has_table_privilege(r.rolname, 'mortgageflow.' || t.tablename, 'DELETE') THEN 'D' ELSE '-' END
       AS rattigheter
FROM pg_tables AS t
CROSS JOIN (VALUES ('mf_handlaggare'), ('mf_senior'), ('mf_utvecklare'), ('mf_testare')) AS r(rolname)
WHERE t.schemaname = 'mortgageflow'
ORDER BY t.tablename, r.rolname;

-- A3 Ingen användare är superuser
SELECT rolname, rolsuper, rolcanlogin, rolcreaterole, rolcreatedb
FROM pg_roles
WHERE rolname IN ('anna_berg', 'lars_dahl', 'erik_lund', 'alex_utvecklare', 'kim_testare')
ORDER BY rolname;

-- #####################################################################
-- DEL B – Tester genom faktisk inloggning
-- Kör varje block i den användarens egen anslutning i pgAdmin.
-- Kör en sats i taget.
-- #####################################################################

-- ---------------------------------------------------------------------
-- Anslutning: anna_berg (mf_handlaggare)
-- ---------------------------------------------------------------------
SET search_path = mortgageflow;
SELECT current_user;                                    -- BT-01 Förväntat: anna_berg
SELECT COUNT(*) AS antal_kunder FROM customer;          -- BT-02 Förväntat: 26
DELETE FROM customer WHERE customer_id = 16;            -- BT-03 Förväntat: fel, rättighet saknas
UPDATE decision SET reason = 'Ändrat' WHERE decision_id = 9;   -- BT-04 Förväntat: fel, rättighet saknas
DROP TABLE document;                                    -- BT-05 Förväntat: fel, måste vara ägare

-- ---------------------------------------------------------------------
-- Anslutning: erik_lund (mf_senior)
-- ---------------------------------------------------------------------
SET search_path = mortgageflow;
SELECT current_user;                                    -- BT-06 Förväntat: erik_lund
BEGIN;                                                  -- BT-07 Förväntat: UPDATE 1
UPDATE decision SET reason = 'Skuldkvot 6,01 över gränsen 6 (kontrollerad av senior)' WHERE decision_id = 9;
ROLLBACK;
DELETE FROM decision WHERE decision_id = 9;             -- BT-08 Förväntat: fel, rättighet saknas

-- ---------------------------------------------------------------------
-- Anslutning: alex_utvecklare (mf_utvecklare)
-- ---------------------------------------------------------------------
SET search_path = mortgageflow;
SELECT current_user;                                    -- BT-09 Förväntat: alex_utvecklare
SELECT city, COUNT(*) FROM customer GROUP BY city;      -- BT-10 Förväntat: antal kunder per ort
SELECT personnummer FROM customer LIMIT 1;              -- BT-11 Förväntat: fel, rättighet saknas
SELECT COUNT(*) FROM financial_info;                    -- BT-12 Förväntat: fel, rättighet saknas
CREATE TABLE prov_tabell (id INTEGER PRIMARY KEY);      -- BT-13 Förväntat: CREATE TABLE
DROP TABLE prov_tabell;                                 -- BT-14 Förväntat: DROP TABLE (egen tabell)
ALTER TABLE application ADD COLUMN test TEXT;           -- BT-15 Förväntat: fel, måste vara ägare
UPDATE application SET status = 'Godkänd' WHERE application_id = 17;   -- BT-16 Förväntat: fel, rättighet saknas

-- ---------------------------------------------------------------------
-- Anslutning: kim_testare (mf_testare)
-- ---------------------------------------------------------------------
SET search_path = mortgageflow;
SELECT current_user;                                    -- BT-17 Förväntat: kim_testare
BEGIN;                                                  -- BT-18 Förväntat: DELETE 1 och DELETE 1
DELETE FROM financial_info WHERE customer_id = 16;
DELETE FROM customer WHERE customer_id = 16;
ROLLBACK;
ALTER TABLE customer ADD COLUMN test TEXT;              -- BT-19 Förväntat: fel, måste vara ägare
CREATE TABLE mortgageflow.prov_tabell (id INTEGER);     -- BT-20 Förväntat: fel, rättighet saknas för schema

-- ---------------------------------------------------------------------
-- Anslutning: lars_dahl (mf_handlaggare)
-- ---------------------------------------------------------------------
SELECT current_user;                                    -- BT-21 Förväntat: lars_dahl (kontot fungerar före Scenario 4)


-- #####################################################################
-- DEL C – Förändringar i organisationen (5.5)
-- Ändringarna görs som postgres. Verifieringen görs i användarens anslutning.
-- #####################################################################

-- ---------------------------------------------------------------------
-- Scenario 1 (GRANT): Alex får en ny arbetsuppgift – att rätta
-- virusskanningens status i testdatan. Han behöver UPDATE på document.
-- ---------------------------------------------------------------------
-- postgres: FÖRE
SELECT has_table_privilege('alex_utvecklare', 'mortgageflow.document', 'UPDATE') AS kan_uppdatera;  -- false
-- postgres: ÄNDRING
GRANT UPDATE ON mortgageflow.document TO alex_utvecklare;
-- postgres: EFTER
SELECT has_table_privilege('alex_utvecklare', 'mortgageflow.document', 'UPDATE') AS kan_uppdatera;  -- true
-- alex_utvecklare: VERIFIERING (Förväntat: UPDATE 1)
BEGIN;
UPDATE mortgageflow.document SET virus_scan_status = 'Ren' WHERE document_id = 5;
ROLLBACK;

-- ---------------------------------------------------------------------
-- Scenario 2 (REVOKE): Uppgiften är klar. Alex behöver inte längre uppdatera dokument.
-- ---------------------------------------------------------------------
-- postgres: ÄNDRING
REVOKE UPDATE ON mortgageflow.document FROM alex_utvecklare;
-- postgres: EFTER
SELECT has_table_privilege('alex_utvecklare', 'mortgageflow.document', 'UPDATE') AS kan_uppdatera;  -- false
-- alex_utvecklare: VERIFIERING (Förväntat: fel, rättighet saknas)
UPDATE mortgageflow.document SET virus_scan_status = 'Ren' WHERE document_id = 5;

-- ---------------------------------------------------------------------
-- Scenario 3 (rollbyte): Anna befordras från handläggare till senior handläggare.
-- ---------------------------------------------------------------------
-- postgres: FÖRE och EFTER (kör före och efter ändringen)
SELECT m.rolname AS roll
FROM pg_auth_members AS am
JOIN pg_roles AS r ON r.oid = am.member
JOIN pg_roles AS m ON m.oid = am.roleid
WHERE r.rolname = 'anna_berg';                           -- före: mf_handlaggare, efter: mf_senior
-- postgres: ÄNDRING
GRANT mf_senior TO anna_berg;
REVOKE mf_handlaggare FROM anna_berg;
-- anna_berg: VERIFIERING (logga ut och in igen först; Förväntat: UPDATE 1)
BEGIN;
UPDATE mortgageflow.decision SET reason = 'Kontrollerad av senior' WHERE decision_id = 9;
ROLLBACK;

-- ---------------------------------------------------------------------
-- Scenario 4 (avsluta uppdrag): Lars Dahl har slutat.
-- Kontot stängs för inloggning och rollen tas bort. Kontot raderas inte,
-- så att det går att följa vad Lars har gjort.
-- ---------------------------------------------------------------------
-- postgres: FÖRE och EFTER
SELECT r.rolname, r.rolcanlogin,
       (SELECT string_agg(m.rolname, ', ')
        FROM pg_auth_members am JOIN pg_roles m ON m.oid = am.roleid
        WHERE am.member = r.oid) AS roller
FROM pg_roles AS r
WHERE r.rolname = 'lars_dahl';                           -- före: true, mf_handlaggare. efter: false, inga roller
-- postgres: ÄNDRING
ALTER ROLE lars_dahl NOLOGIN;
REVOKE mf_handlaggare FROM lars_dahl;
-- lars_dahl: VERIFIERING – försök ansluta i pgAdmin.
-- Förväntat: fel, rollen "lars_dahl" tillåts inte logga in.

