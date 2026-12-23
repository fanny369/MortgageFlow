from datetime import date
import psycopg
import pytest


def test_tc01_dubblett_av_kund_id(conn):
    # Steg 1: kund 1 finns
    antal = conn.execute(
        "SELECT COUNT(*) FROM customer WHERE customer_id = 1"
    ).fetchone()[0]
    assert antal == 1

    # Steg 2 och 3: ny kund med customer_id = 1 ska avvisas av customer_pkey
    with pytest.raises(psycopg.errors.UniqueViolation) as fel:
        conn.execute("""
            INSERT INTO customer (customer_id, personnummer, first_name, last_name,
                                  email, address, postal_code, city, civil_status)
            VALUES (1, '19920101-2393', 'Test', 'Testsson', 'tc01@example.test',
                    'Testvägen 1', '123 45', 'Stockholm', 'Ogift')
        """)
    assert fel.value.diag.constraint_name == "customer_pkey"

    # Steg 4: antalet kunder har inte ändrats
    conn.rollback()
    antal = conn.execute("SELECT COUNT(*) FROM customer").fetchone()[0]
    assert antal == 26




def test_tc02_ny_kund_med_nytt_id(conn):
    # Steg 1: kund 27 finns inte
    antal = conn.execute(
        "SELECT COUNT(*) FROM customer WHERE customer_id = 27"
    ).fetchone()[0]
    assert antal == 0

    # Steg 2: lägg in kund 27 utan status och datum
    conn.execute("""
        INSERT INTO customer (customer_id, personnummer, first_name, last_name,
                              email, address, postal_code, city, civil_status)
        VALUES (27, '19920101-2393', 'Test', 'Testsson', 'tc02@example.test',
                'Testvägen 1', '123 45', 'Stockholm', 'Ogift')
    """)

    # Steg 3: status ska bli Aktiv och datumet dagens (DEFAULT)
    status, skapad = conn.execute(
        "SELECT status, created_date FROM customer WHERE customer_id = 27"
    ).fetchone()
    assert status == "Aktiv"
    assert skapad == date.today()



def test_tc03_ansokan_for_bostad_som_inte_finns(conn):
    # steg 1: bostad 999 finns inte
    antal = conn.execute(
        "SELECT COUNT(*) FROM property WHERE property_id = 999"
    ).fetchone()[0]
    assert antal == 0

    # steg 2 och 3: ansökan med property_id = 999 ska avvisas
    with pytest.raises(psycopg.errors.ForeignKeyViolation) as fel:
        conn.execute("""
            INSERT INTO application(application_id,property_id,loan_amount)
            VALUES (23, 999, 2000000)
        """)
    assert fel.value.diag.constraint_name == "application_property_id_fkey"

    # steg4:ansökan 23 finns inte
    conn.rollback()
    antal = conn.execute(
        "SELECT COUNT(*) FROM application WHERE application_id = 23"
    ).fetchone()[0]
    assert antal == 0
    
