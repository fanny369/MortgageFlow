# Testplan

## Syfte

Kontrollera att databasen skyddar data enligt verksamhetsreglerna, att behörigheterna följer principen om minsta möjliga behörighet och att testdatan går att lita på.

## Vad som testas

| Område | Hur | Fil |
|---|---|---|
| Krav och verksamhetsregler | SQL-frågor som visar att data stämmer med reglerna | `sql/04_fragor.sql` |
| Dataintegritet | Ett negativt och ett positivt testfall per område | `sql/05_integritetstester.sql` |
| Transaktioner | COMMIT, ROLLBACK och SAVEPOINT | `sql/06_transaktioner.sql` |
| Behörigheter | Inloggning som varje användare, tillåtna och nekade operationer | `sql/08_behorighetstester.sql` |
| Testdatans kvalitet | Datumordning mellan tabeller | `sql/09_datumkontroll.sql` |

## Vad som inte testas

- Prestanda och stora datamängder
- Flera användare som ändrar samma ärende samtidigt
- Gränssnitt och API

## Testtekniker

- Gränsvärdesanalys, t.ex. lån på 4 999 999, 5 000 000 och 5 000 001 kr och en fil på exakt 10 MB
- Ekvivalensklasser, t.ex. olika anställningsformer och bostadstyper
- Positiva och negativa tester

## Testmiljö

- PostgreSQL 18 och pgAdmin 4
- Databasen `mortgageflow_test`, schemat `mortgageflow`
- Endast syntetisk testdata. Personnummer från Skatteverkets testpersonnummer
- Testdatan återställs med `sql/03_aterstall_testdata.sql` och `sql/02_testdata.sql`

## Godkänt

Ett testfall är godkänt när faktiskt resultat stämmer med förväntat resultat. Avvikelser skrivs in i [buggrapporter.md](buggrapporter.md).

