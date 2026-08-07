CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text NOT NULL UNIQUE,
  password_hash text NOT NULL,
  first_name text NOT NULL,
  last_name text NOT NULL,
  phone text,
  currency_code text NOT NULL DEFAULT 'TZS',
  created_at timestamptz NOT NULL DEFAULT now()
);

-- One snapshot per user: the phone stays the source of truth, this is only a
-- copy to restore from. Storing it as a single jsonb document (rather than
-- mirroring the app's eight tables) keeps the server out of the business of
-- understanding the app's schema — the phone owns the format.
CREATE TABLE IF NOT EXISTS backups (
  user_id uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  payload jsonb NOT NULL,
  device_name text,
  -- Lets the app refuse a snapshot written by a newer release.
  schema_version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
