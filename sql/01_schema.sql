-- MortgageFlow –  Skapa databasstruktur
-- Databas: mortgageflow_test (PostgreSQL)
-- Kör som postgres, ansluten till mortgageflow_test.

CREATE SCHEMA mortgageflow;
REVOKE ALL ON SCHEMA mortgageflow FROM PUBLIC;

-- MF-01 Kundregistrering
CREATE TABLE mortgageflow.customer (
    customer_id   INTEGER PRIMARY KEY,
    personnummer  VARCHAR(13) NOT NULL UNIQUE
                  CHECK (personnummer ~ '^[0-9]{8}-[0-9]{4}$'),
    first_name    VARCHAR(50)  NOT NULL,
    last_name     VARCHAR(50)  NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE
                  CHECK (email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    phone         VARCHAR(12)
                  CHECK (phone ~ '^\+46[1-9][0-9]{6,8}$'),
    address       VARCHAR(100) NOT NULL
                  CHECK (length(trim(address)) > 0),
    postal_code   VARCHAR(6) NOT NULL
                  CHECK (postal_code ~ '^[0-9]{3} ?[0-9]{2}$'),
    city          VARCHAR(50) NOT NULL,
    civil_status  VARCHAR(20) NOT NULL
                  CHECK (civil_status IN ('Ogift','Gift','Sambo','Skild','Änka/Änkling')),
    status        VARCHAR(20) NOT NULL DEFAULT 'Aktiv'
                  CHECK (status IN ('Aktiv','Inaktiv')),
    created_date  DATE NOT NULL DEFAULT CURRENT_DATE
);

-- MF-03 Ekonomiska uppgifter
CREATE TABLE mortgageflow.financial_info (
    financial_info_id INTEGER PRIMARY KEY,
    customer_id       INTEGER NOT NULL
        REFERENCES mortgageflow.customer(customer_id) ON DELETE RESTRICT,
    employment_type   VARCHAR(30) NOT NULL
        CHECK (employment_type IN (
            'Tillsvidareanställd', 'Visstidsanställd', 'Timanställd',
            'Egenföretagare', 'Pensionär', 'Student', 'Arbetslös'
        )),
    employer          VARCHAR(100),
    annual_income     DECIMAL(12,2) NOT NULL CHECK (annual_income >= 0),
    monthly_expenses  DECIMAL(12,2) NOT NULL CHECK (monthly_expenses >= 0),
    other_debts       DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (other_debts >= 0),
    registered_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    CHECK (
        employment_type NOT IN ('Tillsvidareanställd', 'Visstidsanställd', 'Timanställd')
        OR employer IS NOT NULL
    )
);

-- MF-04 Bostadsinformation
CREATE TABLE mortgageflow.property (
    property_id    INTEGER PRIMARY KEY,
    property_type  VARCHAR(20) NOT NULL
        CHECK (property_type IN ('Bostadsrätt', 'Villa', 'Radhus', 'Fritidshus')),
    address        VARCHAR(100) NOT NULL
        CHECK (length(trim(address)) > 0),
    postal_code    VARCHAR(6) NOT NULL
        CHECK (postal_code ~ '^[0-9]{3} ?[0-9]{2}$'),
    city           VARCHAR(50) NOT NULL,
    market_value   DECIMAL(12,2) NOT NULL
        CHECK (market_value > 0)
);

-- MF-02 Bolåneansökan
CREATE TABLE mortgageflow.application (
    application_id    INTEGER PRIMARY KEY,
    property_id       INTEGER NOT NULL
        REFERENCES mortgageflow.property(property_id) ON DELETE RESTRICT,
    loan_amount       DECIMAL(12,2) NOT NULL CHECK (loan_amount > 0),
    down_payment      DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (down_payment >= 0),
    application_date  DATE NOT NULL DEFAULT CURRENT_DATE,
    status            VARCHAR(30) NOT NULL DEFAULT 'Ny'
        CHECK (status IN (
            'Ny', 'Under granskning', 'Komplettering krävs', 'Kreditkontroll pågår',
            'Godkänd', 'Avslagen', 'Utbetald'
        ))
);

-- MF-02 Sökande och medsökande
CREATE TABLE mortgageflow.application_applicant (
    application_id  INTEGER NOT NULL
        REFERENCES mortgageflow.application(application_id) ON DELETE RESTRICT,
    customer_id     INTEGER NOT NULL
        REFERENCES mortgageflow.customer(customer_id) ON DELETE RESTRICT,
    applicant_role  VARCHAR(20) NOT NULL
        CHECK (applicant_role IN ('Huvudsökande', 'Medsökande')),
    PRIMARY KEY (application_id, customer_id)
);

CREATE UNIQUE INDEX one_main_applicant
    ON mortgageflow.application_applicant (application_id)
    WHERE applicant_role = 'Huvudsökande';

-- MF-05 Kreditbedömning
CREATE TABLE mortgageflow.credit_assessment (
    credit_assessment_id  INTEGER PRIMARY KEY,
    application_id        INTEGER NOT NULL
        REFERENCES mortgageflow.application(application_id) ON DELETE RESTRICT,
    -- Från kreditupplysningen
    credit_score          INTEGER NOT NULL CHECK (credit_score BETWEEN 0 AND 1000),
    payment_remarks       INTEGER NOT NULL DEFAULT 0 CHECK (payment_remarks >= 0),
    debt_balance          DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (debt_balance >= 0),
    taxed_income          DECIMAL(12,2) NOT NULL CHECK (taxed_income >= 0),
    -- Beräknat av MortgageFlow
    debt_ratio            DECIMAL(5,2) NOT NULL CHECK (debt_ratio >= 0),
    loan_to_value         DECIMAL(5,2) NOT NULL CHECK (loan_to_value >= 0),
    risk_level            VARCHAR(10) NOT NULL
        CHECK (risk_level IN ('Låg', 'Medel', 'Hög')),
    assessment_date       DATE NOT NULL DEFAULT CURRENT_DATE
);

-- MF-06, MF-07, MF-08 Anställda och roller
CREATE TABLE mortgageflow.employee (
    employee_id      INTEGER PRIMARY KEY,
    employee_number  VARCHAR(10) NOT NULL UNIQUE
        CHECK (employee_number ~ '^[A-Z]{1,3}[0-9]{4}$'),
    first_name       VARCHAR(50) NOT NULL,
    last_name        VARCHAR(50) NOT NULL,
    email            VARCHAR(100) NOT NULL UNIQUE
        CHECK (email ~ '^[A-Za-z0-9._%+-]+@nordfinance\.test$'),
    role             VARCHAR(30) NOT NULL
        CHECK (role IN ('Handläggare', 'Senior handläggare', 'Administratör', 'System')),
    status           VARCHAR(20) NOT NULL DEFAULT 'Aktiv'
        CHECK (status IN ('Aktiv', 'Inaktiv'))
);

-- MF-06 Beslut
CREATE TABLE mortgageflow.decision (
    decision_id             INTEGER PRIMARY KEY,
    application_id          INTEGER NOT NULL
        REFERENCES mortgageflow.application(application_id) ON DELETE RESTRICT,
    decision                VARCHAR(20) NOT NULL
        CHECK (decision IN ('Godkänd', 'Avslagen', 'Komplettering krävs')),
    decision_date           DATE NOT NULL DEFAULT CURRENT_DATE,
    case_officer_id         INTEGER NOT NULL
        REFERENCES mortgageflow.employee(employee_id) ON DELETE RESTRICT,
    senior_case_officer_id  INTEGER
        REFERENCES mortgageflow.employee(employee_id) ON DELETE RESTRICT,
    reason                  VARCHAR(500),
    CHECK (decision = 'Godkänd'
           OR (reason IS NOT NULL AND length(trim(reason)) > 0)),
    CHECK (senior_case_officer_id IS NULL OR senior_case_officer_id <> case_officer_id)
);

CREATE UNIQUE INDEX one_final_decision
    ON mortgageflow.decision (application_id)
    WHERE decision IN ('Godkänd', 'Avslagen');

-- MF-08 Historik och spårbarhet
CREATE TABLE mortgageflow.application_history (
    history_id      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    application_id  INTEGER NOT NULL
        REFERENCES mortgageflow.application(application_id) ON DELETE RESTRICT,
    old_status      VARCHAR(30)
        CHECK (old_status IN (
            'Ny', 'Under granskning', 'Komplettering krävs', 'Kreditkontroll pågår',
            'Godkänd', 'Avslagen', 'Utbetald'
        )),
    new_status      VARCHAR(30) NOT NULL
        CHECK (new_status IN (
            'Ny', 'Under granskning', 'Komplettering krävs', 'Kreditkontroll pågår',
            'Godkänd', 'Avslagen', 'Utbetald'
        )),
    changed_by_id   INTEGER NOT NULL
        REFERENCES mortgageflow.employee(employee_id) ON DELETE RESTRICT,
    db_user         VARCHAR(50) NOT NULL DEFAULT CURRENT_USER,
    changed_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (old_status IS NULL OR old_status <> new_status)
);

-- MF-02, MF-08 Dokument
CREATE TABLE mortgageflow.document (
    document_id              INTEGER PRIMARY KEY,
    application_id           INTEGER NOT NULL
        REFERENCES mortgageflow.application(application_id) ON DELETE RESTRICT,
    document_type            VARCHAR(30) NOT NULL
        CHECK (document_type IN ('Anställningsintyg', 'Lönespecifikation',
               'Köpekontrakt', 'Värdering', 'Övrigt')),
    file_name                VARCHAR(255) NOT NULL
        CHECK (length(trim(file_name)) > 0),
    file_format              VARCHAR(3) NOT NULL
        CHECK (file_format IN ('PDF', 'JPG', 'PNG')),
    file_size_bytes          INTEGER NOT NULL
        CHECK (file_size_bytes > 0 AND file_size_bytes <= 10485760),
    version                  INTEGER NOT NULL DEFAULT 1
        CHECK (version >= 1),
    virus_scan_status        VARCHAR(20) NOT NULL DEFAULT 'Ej skannad'
        CHECK (virus_scan_status IN ('Ej skannad', 'Ren', 'Infekterad')),
    uploaded_by_customer_id  INTEGER
        REFERENCES mortgageflow.customer(customer_id) ON DELETE RESTRICT,
    uploaded_by_employee_id  INTEGER
        REFERENCES mortgageflow.employee(employee_id) ON DELETE RESTRICT,
    uploaded_at              TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (application_id, file_name, version),
    CHECK (num_nonnulls(uploaded_by_customer_id, uploaded_by_employee_id) = 1)
);


