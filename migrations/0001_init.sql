-- 0001_init.sql — inquiries table for the B2B inquiry form.
CREATE TABLE IF NOT EXISTS inquiries (
  id TEXT PRIMARY KEY,
  created_at TEXT NOT NULL,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  company TEXT,
  country TEXT NOT NULL,
  buyer_type TEXT NOT NULL,
  categories TEXT,          -- JSON array of category slugs
  message TEXT NOT NULL,
  source TEXT,
  status TEXT NOT NULL DEFAULT 'new'
);
CREATE INDEX IF NOT EXISTS idx_inquiries_created_at ON inquiries (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_inquiries_email ON inquiries (email);
