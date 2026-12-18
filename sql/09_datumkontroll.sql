-- MortgageFlow – Kontroll av datumordningen i testdatan
-- Varje rad ska ge 0. En siffra större än 0 betyder att testdatan har
-- händelser i fel ordning, t.ex. utbetalning före beslut.

SET search_path = mortgageflow;

SELECT 'Slutstatus i historiken har annat datum än beslutet' AS kontroll, COUNT(*) AS antal_fel
FROM application_history h
JOIN decision d ON d.application_id = h.application_id AND d.decision = h.new_status
WHERE h.new_status IN ('Godkänd', 'Avslagen') AND h.changed_at::date <> d.decision_date
UNION ALL
SELECT 'Utbetald före eller samma dag som beslutet', COUNT(*)
FROM application_history u
JOIN decision d ON d.application_id = u.application_id AND d.decision = 'Godkänd'
WHERE u.new_status = 'Utbetald' AND u.changed_at::date <= d.decision_date
UNION ALL
SELECT 'Komplettering i historiken har annat datum än beslutet', COUNT(*)
FROM application_history h
JOIN decision d ON d.application_id = h.application_id AND d.decision = h.new_status
WHERE h.new_status = 'Komplettering krävs' AND h.changed_at::date <> d.decision_date
UNION ALL
SELECT 'Kreditbedömning före kreditkontrollen startade', COUNT(*)
FROM credit_assessment c
JOIN application_history h ON h.application_id = c.application_id AND h.new_status = 'Kreditkontroll pågår'
WHERE c.assessment_date < h.changed_at::date
UNION ALL
SELECT 'Ekonomiska uppgifter registrerade före kunden', COUNT(*)
FROM financial_info f
JOIN customer c ON c.customer_id = f.customer_id
WHERE f.registered_date < c.created_date;

