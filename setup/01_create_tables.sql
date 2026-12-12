-- ============================================================================
-- Oracle SQL'e Giris egitimi: tablolar / tables
--
-- Creates the 7 course tables. Safe to re-run: existing course tables are
-- dropped first, together with their data.
-- Works on Oracle 19c and 23ai/26ai. Run 02_load_data.sql afterwards.
-- In the FreeSQL worksheet use "Run Script".
-- ============================================================================

BEGIN
  FOR t IN (SELECT table_name
              FROM user_tables
             WHERE table_name IN ('TRANSACTIONS', 'CARDS', 'LOANS', 'ACCOUNTS',
                                  'FX_RATES', 'MERCHANTS', 'CUSTOMERS')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
  END LOOP;
END;
/

CREATE TABLE customers (
  customer_id   NUMBER(6)     CONSTRAINT pk_customers PRIMARY KEY,
  full_name     VARCHAR2(60)  NOT NULL,
  city          VARCHAR2(30),
  segment       VARCHAR2(10)  NOT NULL,
  birth_date    DATE,
  signup_date   DATE          NOT NULL
);

CREATE TABLE merchants (
  merchant_id    NUMBER(5)     CONSTRAINT pk_merchants PRIMARY KEY,
  merchant_name  VARCHAR2(60)  NOT NULL,
  category       VARCHAR2(20)  NOT NULL,
  mcc_code       VARCHAR2(4)   NOT NULL,
  city           VARCHAR2(30)
);

CREATE TABLE accounts (
  account_id    NUMBER(7)     CONSTRAINT pk_accounts PRIMARY KEY,
  customer_id   NUMBER(6)     NOT NULL
                CONSTRAINT fk_accounts_customer REFERENCES customers (customer_id),
  iban          VARCHAR2(26)  NOT NULL CONSTRAINT uq_accounts_iban UNIQUE,
  currency      VARCHAR2(3)   NOT NULL,
  account_type  VARCHAR2(10)  NOT NULL,
  open_date     DATE          NOT NULL,
  status        VARCHAR2(10)  NOT NULL
);

CREATE TABLE cards (
  card_id       NUMBER(7)     CONSTRAINT pk_cards PRIMARY KEY,
  account_id    NUMBER(7)     NOT NULL
                CONSTRAINT fk_cards_account REFERENCES accounts (account_id),
  card_type     VARCHAR2(10)  NOT NULL,
  brand         VARCHAR2(12)  NOT NULL,
  credit_limit  NUMBER(12,2),
  issue_date    DATE          NOT NULL,
  status        VARCHAR2(10)  NOT NULL
);

CREATE TABLE transactions (
  txn_id        NUMBER(9)     CONSTRAINT pk_transactions PRIMARY KEY,
  account_id    NUMBER(7)     NOT NULL
                CONSTRAINT fk_txn_account REFERENCES accounts (account_id),
  card_id       NUMBER(7)     CONSTRAINT fk_txn_card REFERENCES cards (card_id),
  merchant_id   NUMBER(5)     CONSTRAINT fk_txn_merchant REFERENCES merchants (merchant_id),
  txn_date      DATE          NOT NULL,
  amount        NUMBER(14,2)  NOT NULL,
  currency      VARCHAR2(3)   NOT NULL,
  txn_type      VARCHAR2(20)  NOT NULL,
  channel       VARCHAR2(10),
  status        VARCHAR2(10)  NOT NULL
);

CREATE TABLE loans (
  loan_id       NUMBER(7)     CONSTRAINT pk_loans PRIMARY KEY,
  customer_id   NUMBER(6)     NOT NULL
                CONSTRAINT fk_loans_customer REFERENCES customers (customer_id),
  product       VARCHAR2(10)  NOT NULL,
  principal     NUMBER(14,2)  NOT NULL,
  annual_rate   NUMBER(5,2)   NOT NULL,
  term_months   NUMBER(3)     NOT NULL,
  start_date    DATE          NOT NULL,
  status        VARCHAR2(10)  NOT NULL
);

CREATE TABLE fx_rates (
  rate_date     DATE          NOT NULL,
  currency      VARCHAR2(3)   NOT NULL,
  try_rate      NUMBER(10,4)  NOT NULL,
  CONSTRAINT pk_fx_rates PRIMARY KEY (rate_date, currency)
);
