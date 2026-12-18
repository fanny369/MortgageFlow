-- MortgageFlow – Återställ testdata
-- Tar bort all testdata i omvänd ordning mot inläsningen (främmande nycklar
-- med ON DELETE RESTRICT kräver det). Kör därefter 02_testdata.sql igen.
-- Körs i en transaktion: om något går fel ändras ingenting.

BEGIN;

DELETE FROM mortgageflow.document;
DELETE FROM mortgageflow.application_history;
DELETE FROM mortgageflow.decision;
DELETE FROM mortgageflow.credit_assessment;
DELETE FROM mortgageflow.application_applicant;
DELETE FROM mortgageflow.application;
DELETE FROM mortgageflow.financial_info;
DELETE FROM mortgageflow.property;
DELETE FROM mortgageflow.customer;
DELETE FROM mortgageflow.employee;

-- Nollställ den automatiska numreringen i historiktabellen
ALTER TABLE mortgageflow.application_history ALTER COLUMN history_id RESTART WITH 1;

COMMIT;

