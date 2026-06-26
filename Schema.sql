-- ════════════════════════════════════════════════════════════
--  MURUKALI — Combined Database Schema (Finance + Tracker)
--  Run this ONCE on your Neon Postgres database
--  (Neon dashboard → SQL Editor → paste & run)
-- ════════════════════════════════════════════════════════════

-- ───────────────────────────────────────────────
-- AUTH (shared by both apps)
-- ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS admin_users (
  id            SERIAL PRIMARY KEY,
  email         TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  created_at    TIMESTAMPTZ DEFAULT now()
);

-- ───────────────────────────────────────────────
-- MURUKALI FINANCE TABLES
-- ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS fin_transactions (
  id          SERIAL PRIMARY KEY,
  client_id   TEXT,
  client_name TEXT,
  date        DATE NOT NULL,
  momo_out    NUMERIC DEFAULT 0,
  cred_out    NUMERIC DEFAULT 0,
  fix_out     NUMERIC DEFAULT 0,
  cash_out    NUMERIC DEFAULT 0,
  momo_in     NUMERIC DEFAULT 0,
  cred_in     NUMERIC DEFAULT 0,
  fix_in      NUMERIC DEFAULT 0,
  cash_in     NUMERIC DEFAULT 0,
  notes       TEXT,
  rider_name  TEXT,
  rider_pay   NUMERIC DEFAULT 0,
  created_at  TIMESTAMPTZ DEFAULT now()
);

-- One order (fin_transactions row) can contain several products — each
-- product line records what it cost on the market and which buying
-- agent collected it.
CREATE TABLE IF NOT EXISTS fin_order_products (
  id             SERIAL PRIMARY KEY,
  transaction_id INTEGER NOT NULL REFERENCES fin_transactions(id) ON DELETE CASCADE,
  product_name   TEXT,
  buy_price      NUMERIC DEFAULT 0,
  buying_agent   TEXT,
  created_at     TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_order_products_tx ON fin_order_products(transaction_id);

CREATE TABLE IF NOT EXISTS fin_expenses (
  id          SERIAL PRIMARY KEY,
  description TEXT,
  category    TEXT,
  date        DATE NOT NULL,
  amount      NUMERIC DEFAULT 0,
  pay_method  TEXT DEFAULT 'momo_out',
  created_at  TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS fin_stock (
  id          SERIAL PRIMARY KEY,
  item_name   TEXT,
  date        DATE NOT NULL,
  qty         NUMERIC DEFAULT 0,
  cost_unit   NUMERIC DEFAULT 0,
  payment     TEXT,
  no_sold     NUMERIC DEFAULT 0,
  remaining   NUMERIC DEFAULT 0,
  sell_cost   NUMERIC DEFAULT 0,
  created_at  TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS fin_opening_balances (
  id         SERIAL PRIMARY KEY,
  date       DATE UNIQUE NOT NULL,
  momo       NUMERIC DEFAULT 0,
  cash       NUMERIC DEFAULT 0,
  fix_momo   NUMERIC DEFAULT 0,
  cred_dpo   NUMERIC DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS fin_fund_movements (
  id          SERIAL PRIMARY KEY,
  description TEXT,
  date        DATE NOT NULL,
  from_acct   TEXT,
  to_acct     TEXT,
  amount      NUMERIC DEFAULT 0,
  created_at  TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS fin_liquidity (
  id         SERIAL PRIMARY KEY,
  date       DATE UNIQUE NOT NULL,
  momo       NUMERIC DEFAULT 0,
  cash       NUMERIC DEFAULT 0,
  fix_momo   NUMERIC DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ───────────────────────────────────────────────
-- MURUKALI PERFORMANCE TRACKER TABLES
-- ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS roles (
  id         SERIAL PRIMARY KEY,
  name       TEXT UNIQUE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS agents (
  id         SERIAL PRIMARY KEY,
  name       TEXT NOT NULL,
  role       TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS tracker_orders (
  id         SERIAL PRIMARY KEY,
  agent_id   INTEGER REFERENCES agents(id) ON DELETE CASCADE,
  year       INTEGER NOT NULL,
  month      INTEGER NOT NULL,
  date_key   TEXT NOT NULL,
  num        TEXT NOT NULL,
  products   INTEGER DEFAULT 1,
  refunded   BOOLEAN DEFAULT false,
  worse      BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ───────────────────────────────────────────────
-- SEED DATA — default roles (Tracker app)
-- ───────────────────────────────────────────────
INSERT INTO roles (name) VALUES
  ('Buying Agent'),
  ('QA Lead'),
  ('Customer Support')
ON CONFLICT (name) DO NOTHING;

-- ───────────────────────────────────────────────
-- INDEXES for common queries
-- ───────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_fin_tx_date ON fin_transactions(date);
CREATE INDEX IF NOT EXISTS idx_fin_exp_date ON fin_expenses(date);
CREATE INDEX IF NOT EXISTS idx_fin_stock_date ON fin_stock(date);
CREATE INDEX IF NOT EXISTS idx_tracker_orders_agent ON tracker_orders(agent_id);
CREATE INDEX IF NOT EXISTS idx_tracker_orders_datekey ON tracker_orders(date_key);