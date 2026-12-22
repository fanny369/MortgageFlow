def test_ansluten_till_ratt_databas(conn):
    rad = conn.execute("SELECT current_database()").fetchone()
    assert rad[0] == "mortgageflow_test"


def test_det_finns_26_kunder(conn):
    antal = conn.execute("SELECT COUNT(*) FROM customer").fetchone()[0]
    assert antal == 26