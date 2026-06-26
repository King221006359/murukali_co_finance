-- Run this ONCE on your existing Neon database (SQL Editor → paste & run).
-- Safe to run even if some parts already exist — every step is idempotent.
-- Does NOT touch or delete any existing data.

ALTER TABLE fin_transactions ADD COLUMN IF NOT EXISTS rider_name TEXT;
ALTER TABLE fin_transactions ADD COLUMN IF NOT EXISTS rider_pay NUMERIC DEFAULT 0;

CREATE TABLE IF NOT EXISTS fin_order_products (
  id             SERIAL PRIMARY KEY,
  transaction_id INTEGER NOT NULL REFERENCES fin_transactions(id) ON DELETE CASCADE,
  product_name   TEXT,
  buy_price      NUMERIC DEFAULT 0,
  buying_agent   TEXT,
  created_at     TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_order_products_tx ON fin_order_products(transaction_id);
