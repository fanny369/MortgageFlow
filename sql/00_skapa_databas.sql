-- MortgageFlow – Skapa databasen
-- Kör som postgres, ansluten till databasen postgres (inte mortgageflow_test).
-- Anslut sedan till mortgageflow_test och kör filerna i nummerordning:
--   01_schema.sql, 02_testdata.sql, 04–06 (frågor och tester),
--   07_roller.sql, 08_behorighetstester.sql, 09_datumkontroll.sql.
--   03_aterstall_testdata.sql används bara för att återställa testdatan.

CREATE DATABASE mortgageflow_test;

