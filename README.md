# MortgageFlow

En testdatabas i PostgreSQL för en påhittad bolåneprocess. Jag gjorde den som slutuppgift i kursen Testdata, testmiljöer och GDPR, hösten 2026.

Uppgiften var att bygga en databas för banken MortgageFlow, fylla den med syntetisk testdata och sedan testa regler, transaktioner och behörigheter. Fokus låg mer på testning och dataskydd än på själva databasen.

## Vad som finns i databasen

Tio tabeller i schemat `mortgageflow`:

- `customer`, `financial_info` och `property` för kunder, ekonomi och bostäder
- `application` och `application_applicant` för ansökningar och medsökande
- `credit_assessment` och `decision` för kreditbedömning och beslut
- `employee` för handläggare och seniora handläggare
- `application_history` för statusändringar
- `document` för uppladdade filer

Många regler ligger direkt i databasen som CHECK-villkor, främmande nycklar och unika index. Till exempel kan en ansökan bara ha en huvudsökande, ett avslag måste ha en motivering och en fil får inte vara större än 10 MB.

## Filer

| Fil | Innehåll |
|---|---|
| `00_skapa_databas.sql` | Skapar databasen `mortgageflow_test` |
| `01_schema.sql` | Tabeller, villkor och index |
| `02_testdata.sql` | Syntetisk testdata |
| `03_aterstall_testdata.sql` | Tömmer tabellerna så att testdatan kan läsas in igen |
| `04_fragor.sql` | 22 SQL-frågor (sökning, JOIN, gruppering) |
| `05_integritetstester.sql` | 14 testfall för villkor och relationer |
| `06_transaktioner.sql` | Tester med COMMIT, ROLLBACK och SAVEPOINT |
| `07_roller.sql` | Fyra roller och fem användare |
| `08_behorighetstester.sql` | Behörighetstester och ändrade behörigheter |
| `09_datumkontroll.sql` | Kontroller av att datumen i olika tabeller stämmer |

## Köra projektet

Jag har använt PostgreSQL 18 och pgAdmin 4.

1. Kör `00_skapa_databas.sql` och anslut sedan till `mortgageflow_test`.
2. Kör `01_schema.sql` och därefter `02_testdata.sql`.
3. Övriga filer kan köras i valfri ordning. Testerna i 05 och 06 körs steg för steg, eftersom flera av dem ska ge fel.
4. Vill man börja om med testdatan kör man `03` och sedan `02` igen.

I `07_roller.sql` står `BYT_TILL_EGET_LOSENORD` i stället för riktiga lösenord. Byt ut dem innan du kör filen.


## Testning

Testerna är kravbaserade: varje testfall är kopplat till ett krav. Jag har använt gränsvärdesanalys, ekvivalensklasser och både positiva och negativa tester. Prestanda, samtidiga användare och API testas inte, eftersom projektet bara har en databas med liten testdata.

- [Krav](docs/krav.md)
- [Testfall](docs/testfall.md)
- [Testresultat](docs/testresultat.md)
- [Buggrapporter](docs/buggrapporter.md)
- [Behörighetsmatris](docs/behorighetsmatris.md)

## Automatiserade tester

Testfallen i `sql/05_integritetstester.sql` automatiseras med Python och pytest. Testerna ligger i mappen `tests/` och heter som testfallen, till exempel `test_tc01_dubblett_av_kund_id`. Varje test körs i en transaktion som rullas tillbaka efteråt, så testdatan ändras inte.

Så kör du testerna:

1. Skapa databasen och läs in testdatan enligt stegen ovan.
2. Skapa en virtuell miljö och installera paketen:

   ```bash
   python -m venv .venv
   source .venv/Scripts/activate
   pip install -r requirements.txt
   ```

3. Skapa en fil `.env` i projektets rotmapp med uppgifterna till databasen:

   ```
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=mortgageflow_test
   DB_USER=postgres
   DB_PASSWORD=ditt_lösenord
   ```

   Filen finns med i `.gitignore` och laddas aldrig upp.

4. Kör testerna:

   ```bash
   pytest -v
   ```
   
## Roller

| Roll | Kan göra |
|---|---|
| `mf_handlaggare` | Läsa ärenden och kunder, registrera beslut och historik |
| `mf_senior` | Samma som handläggare, och dessutom ändra beslut |
| `mf_utvecklare` | Läsa strukturen och vissa kolumner, men inte personnummer eller ekonomi |
| `mf_testare` | Läsa och ändra allt, för att kunna återställa testdatan |

Ingen av användarna är superuser, och `PUBLIC` har inte rätt att ansluta till databasen.

## Testdata och GDPR

All data är påhittad. Personnumren kommer från Skatteverkets lista med testpersonnummer, och e-postadresserna slutar på `example.test` eller `nordfinance.test`.

Testdatan är vald utifrån reglerna, inte för att få många rader. Därför finns till exempel lån på 4 999 999, 5 000 000 och 5 000 001 kr, en fil på exakt 10 MB och alla sju statusar.

## Begränsningar

- En handläggare kan se alla ärenden, inte bara sina egna. Det skulle kräva Row Level Security.
- Statusändringar loggas inte automatiskt. Historiken skrivs med en egen INSERT.
- Regler som gäller flera tabeller, till exempel att lånet inte får vara större än bostadens värde, kontrolleras med frågor och inte av databasen.

