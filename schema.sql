-- Run this once with: npm run db:init
-- (after creating the D1 database with: wrangler d1 create tab-db)

CREATE TABLE IF NOT EXISTS businesses (
  id            TEXT PRIMARY KEY,
  business_name TEXT NOT NULL,
  email         TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  bank_code     TEXT NOT NULL,
  account_number TEXT NOT NULL,
  subaccount_code TEXT NOT NULL,
  created_at    TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS links (
  id           TEXT PRIMARY KEY,
  business_id  TEXT NOT NULL,
  description  TEXT NOT NULL,
  amount       INTEGER,           -- in pesewas (100ths of a cedi); NULL = open tab
  currency     TEXT NOT NULL DEFAULT 'GHS',
  created_at   TEXT NOT NULL,
  FOREIGN KEY (business_id) REFERENCES businesses(id)
);

CREATE TABLE IF NOT EXISTS transactions (
  reference       TEXT PRIMARY KEY,
  link_id         TEXT NOT NULL,
  business_id     TEXT NOT NULL,
  email           TEXT NOT NULL,
  amount          INTEGER NOT NULL,   -- in pesewas
  subaccount_code TEXT NOT NULL,
  status          TEXT NOT NULL DEFAULT 'pending',
  created_at      TEXT NOT NULL,
  paid_at         TEXT,               -- set by webhook on charge.success
  FOREIGN KEY (link_id)      REFERENCES links(id),
  FOREIGN KEY (business_id)  REFERENCES businesses(id)
);

-- Index the most common lookup patterns so queries stay fast at volume
CREATE INDEX IF NOT EXISTS idx_links_business     ON links(business_id);
CREATE INDEX IF NOT EXISTS idx_transactions_link  ON transactions(link_id);
CREATE INDEX IF NOT EXISTS idx_transactions_biz   ON transactions(business_id);
CREATE INDEX IF NOT EXISTS idx_businesses_email   ON businesses(email);
